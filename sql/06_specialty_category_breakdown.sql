-- ============================================================================
-- FILE 06: SPECIALTY CATEGORY BREAKDOWN (EA-ED% & TA-TD% Hours & Budget)
-- ============================================================================
DROP VIEW IF EXISTS Plant_Position_Category_Summary;

CREATE VIEW Plant_Position_Category_Summary AS
WITH Category_Hours AS (
    SELECT 
        m.Position,
        COALESCE(m.cat, 'Unassigned') AS Category,
        COUNT(DISTINCT m.Employee_Name) AS Headcount,
        ROUND(SUM(a.Act_Work_hr + a.Rest_Worked_hr + a.Holiday_Worked_hr), 1) AS Category_Worked_Hours,
        ROUND(SUM(m.Accumulated_Monthly_Pay), 2) AS Category_Cost
    FROM Monthly_Cost_Snapshot m
    JOIN Attendance_Summary a 
        ON m.Employee_Name = a.Employee_Name AND m.Year = a.Year AND m.Month = a.Month
    WHERE m.Total_Payable_Days > 0
    GROUP BY m.Position, COALESCE(m.cat, 'Unassigned')
),
Position_Totals AS (
    SELECT 
        Position,
        SUM(Category_Worked_Hours) AS Position_Total_Hours,
        SUM(Category_Cost) AS Position_Total_Cost
    FROM Category_Hours
    GROUP BY Position
)
SELECT 
    c.Position,
    c.Category,
    c.Headcount,
    c.Category_Worked_Hours,
    ROUND((c.Category_Worked_Hours * 100.0) / NULLIF(p.Position_Total_Hours, 0), 2) AS Category_Hours_Share_Pct,
    c.Category_Cost,
    ROUND((c.Category_Cost * 100.0) / NULLIF(p.Position_Total_Cost, 0), 2) AS Category_Budget_Share_Pct
FROM Category_Hours c
JOIN Position_Totals p ON c.Position = p.Position
ORDER BY c.Position, Category_Hours_Share_Pct DESC;

/*SELECT * FROM Plant_Position_Category_Summary;*/
-- 1. Valid categories
SELECT * 
FROM Plant_Position_Category_Summary
WHERE Category != 'Unassigned';

-- 2. Unassigned ("nonsense") records
SELECT * 
FROM Plant_Position_Category_Summary
WHERE Category = 'Unassigned';

