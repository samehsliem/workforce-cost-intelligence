-- ============================================================================
-- FILE 08: FINAL FTE NOMINATION RECOMMENDATION (Contractor-to-Permanent)
-- ============================================================================
DROP VIEW IF EXISTS FTE_Nomination_Analysis;

CREATE VIEW FTE_Nomination_Analysis AS
WITH Overtime_And_Days AS (
    SELECT 
        m.Employee_Name,
        m.Position,
        COALESCE(m.cat, 'Unassigned') AS Category,
        COUNT(DISTINCT (m.Year * 100 + m.Month)) AS Months_Active,
        ROUND(SUM(a.Act_Work_hr), 1) AS Total_Act_Hours,
        ROUND(SUM(a.Comp_overtime_hrs + a.Comp_rest_work_hrs + a.Comp_holiday_work_hrs), 1) AS Total_Weighted_Extra_Hours,
        ROUND(SUM(m.Total_Payable_Days), 1) AS Total_Payable_Days
    FROM Monthly_Cost_Snapshot m
    JOIN Attendance_Summary a 
        ON m.Employee_Name = a.Employee_Name AND m.Year = a.Year AND m.Month = a.Month
    WHERE m.Total_Payable_Days > 0
    GROUP BY m.Employee_Name, m.Position, COALESCE(m.cat, 'Unassigned')
)
SELECT 
    o.Employee_Name,
    o.Position,
    o.Category,
    o.Months_Active,
    r.Individual_Hours AS Total_Actual_Worked_Hours,
    o.Total_Weighted_Extra_Hours,
    r.Weighted_Position_Hours_Rank_Pct,
    r.Individual_Cost AS Total_Contractor_Cost,
    r.Weighted_Position_Budget_Rank_Pct,
    CASE 
        WHEN o.Total_Weighted_Extra_Hours >= 10.0 AND r.Weighted_Position_Hours_Rank_Pct >= 10.0
            THEN 'Tier 1 - Immediate FTE Nomination (High Rank & High Overtime)'
        WHEN o.Total_Weighted_Extra_Hours >= 10.0 
            THEN 'Tier 2 - Nominate for FTE (High Overtime Demand)'
        WHEN r.Weighted_Position_Hours_Rank_Pct >= 10.0
            THEN 'Tier 2 - Nominate for FTE (Core Position Anchor)'
        WHEN o.Total_Weighted_Extra_Hours > 0.0
            THEN 'Tier 3 - Moderate Utilization: Monitor'
        ELSE 'Standard / Low Overtime'
    END AS Final_FTE_Recommendation
FROM Overtime_And_Days o
JOIN Plant_Individual_Nominees r 
    ON o.Employee_Name = r.Employee_Name AND o.Position = r.Position AND o.Category = r.Category
ORDER BY 
    CASE 
        WHEN o.Total_Weighted_Extra_Hours >= 10.0 AND r.Weighted_Position_Hours_Rank_Pct >= 10.0 THEN 1
        WHEN o.Total_Weighted_Extra_Hours >= 10.0 OR r.Weighted_Position_Hours_Rank_Pct >= 10.0 THEN 2
        WHEN o.Total_Weighted_Extra_Hours > 0.0 THEN 3
        ELSE 4
    END,
    r.Weighted_Position_Hours_Rank_Pct DESC,
    o.Total_Weighted_Extra_Hours DESC;

SELECT * FROM FTE_Nomination_Analysis;
