-- ============================================================================
-- FILE 07: INDIVIDUAL CATEGORY SHARE & WEIGHTED PLANT RANKING (HOURS & COST)
-- ============================================================================
DROP VIEW IF EXISTS Plant_Individual_Nominees;

CREATE VIEW Plant_Individual_Nominees AS
WITH Individual_Stats AS (
    SELECT 
        m.Employee_Name,
        m.Position,
        COALESCE(m.cat, 'Unassigned') AS Category,
        ROUND(SUM(a.Act_Work_hr + a.Rest_Worked_hr + a.Holiday_Worked_hr), 1) AS Individual_Hours,
        ROUND(SUM(m.Accumulated_Monthly_Pay), 2) AS Individual_Cost
    FROM Monthly_Cost_Snapshot m
    JOIN Attendance_Summary a 
        ON m.Employee_Name = a.Employee_Name AND m.Year = a.Year AND m.Month = a.Month
    WHERE m.Total_Payable_Days > 0
    GROUP BY m.Employee_Name, m.Position, COALESCE(m.cat, 'Unassigned')
),
Category_Totals AS (
    SELECT 
        Position,
        Category,
        SUM(Individual_Hours) AS Cat_Hours,
        SUM(Individual_Cost) AS Cat_Cost
    FROM Individual_Stats
    GROUP BY Position, Category
),
Position_Totals AS (
    SELECT 
        Position,
        SUM(Individual_Hours) AS Pos_Hours,
        SUM(Individual_Cost) AS Pos_Cost
    FROM Individual_Stats
    GROUP BY Position
)
SELECT 
    i.Employee_Name,
    i.Position,
    i.Category,
    -- HOURS UTILIZATION METRICS
    i.Individual_Hours,
    ROUND((i.Individual_Hours * 100.0) / NULLIF(c.Cat_Hours, 0), 2) AS Individual_Category_Hours_Pct,
    ROUND((c.Cat_Hours * 100.0) / NULLIF(p.Pos_Hours, 0), 2) AS Category_Position_Hours_Pct,
    ROUND((i.Individual_Hours * 100.0) / NULLIF(p.Pos_Hours, 0), 2) AS Weighted_Position_Hours_Rank_Pct,
    -- FINANCIAL BUDGET IMPACT METRICS
    i.Individual_Cost,
    ROUND((i.Individual_Cost * 100.0) / NULLIF(c.Cat_Cost, 0), 2) AS Individual_Category_Cost_Pct,
    ROUND((c.Cat_Cost * 100.0) / NULLIF(p.Pos_Cost, 0), 2) AS Category_Position_Budget_Pct,
    ROUND((i.Individual_Cost * 100.0) / NULLIF(p.Pos_Cost, 0), 2) AS Weighted_Position_Budget_Rank_Pct
FROM Individual_Stats i
JOIN Category_Totals c ON i.Position = c.Position AND i.Category = c.Category
JOIN Position_Totals p ON i.Position = p.Position
ORDER BY i.Position, Weighted_Position_Hours_Rank_Pct DESC;

SELECT * FROM Plant_Individual_Nominees;
