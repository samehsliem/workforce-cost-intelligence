-- ============================================================================
-- FILE 05: STEP 1 ANALYTICS - PLANT UTILIZATION & BUDGET MACRO SPLIT (ATTWH vs. ATEWH)
-- ============================================================================
DROP VIEW IF EXISTS Plant_Utilization_And_Budget;

CREATE VIEW Plant_Utilization_And_Budget AS
WITH Position_Hours AS (
    SELECT 
        m.Position,
        COUNT(DISTINCT m.Employee_Name) AS Headcount,
        ROUND(SUM(a.Act_Work_hr + a.Rest_Worked_hr + a.Holiday_Worked_hr), 1) AS Actual_Worked_Hours,
        ROUND(SUM(m.Accumulated_Monthly_Pay), 2) AS Total_Cost
    FROM Monthly_Cost_Snapshot m
    JOIN Attendance_Summary a 
        ON m.Employee_Name = a.Employee_Name AND m.Year = a.Year AND m.Month = a.Month
    WHERE m.Total_Payable_Days > 0
    GROUP BY m.Position
),
Grand_Totals AS (
    SELECT 
        SUM(Actual_Worked_Hours) AS Total_Plant_Hours,
        SUM(Total_Cost) AS Total_Plant_Cost
    FROM Position_Hours
)
SELECT 
    p.Position,
    p.Headcount,
    p.Actual_Worked_Hours,
    ROUND((p.Actual_Worked_Hours * 100.0) / NULLIF(g.Total_Plant_Hours, 0), 2) AS Hours_Share_Pct,
    p.Total_Cost,
    ROUND((p.Total_Cost * 100.0) / NULLIF(g.Total_Plant_Cost, 0), 2) AS Budget_Share_Pct
FROM Position_Hours p
CROSS JOIN Grand_Totals g;

SELECT * FROM Plant_Utilization_And_Budget;
