-- ============================================================================
-- FILE 03: HR ROSTER & ATTENDANCE SUMMARY TABLES (PK: Employee_Name, Year, Month)
-- ============================================================================

-- 1. HR ROSTER TABLE
CREATE TABLE IF NOT EXISTS HR_Roster (
    Employee_Name TEXT,
    Year INT,
    Month INT,
    Position TEXT CHECK (Position IN ('Eng.', 'Tech.')),
    PRIMARY KEY (Employee_Name, Year, Month)
);

DELETE FROM HR_Roster 
WHERE (Year * 100 + Month) IN (
    SELECT DISTINCT (Year * 100 + Month) 
    FROM Staging_Excel_Import 
    WHERE Employee_Name IS NOT NULL AND TRIM(Employee_Name) != ''
);

INSERT INTO HR_Roster (Employee_Name, Year, Month, Position)
SELECT 
    TRIM(Employee_Name), 
    Year, 
    Month, 
    CASE 
        WHEN LOWER(TRIM(CAST(Position AS TEXT), ' .')) = 'eng' THEN 'Eng.'
        WHEN LOWER(TRIM(CAST(Position AS TEXT), ' .')) = 'tech' THEN 'Tech.'
    END
FROM Staging_Excel_Import
WHERE Employee_Name IS NOT NULL AND TRIM(Employee_Name) != '';

-- 2. ATTENDANCE SUMMARY TABLE (NEW ACT / NET / COMP SCHEMA)
DROP TABLE IF EXISTS Attendance_Summary;

CREATE TABLE Attendance_Summary (
    Employee_Name TEXT,
    Year INT,
    Month INT,
    Act_work_days REAL,
    Non_Work_day REAL,
    Act_rest_days REAL,
    Net_rest_days REAL,
    Act_work_rest_days REAL,
    Act_Holiday_days REAL,
    Net_Holiday_days REAL,
    Act_work_holidays REAL,
    Act_Work_hr REAL,
    Stander_work_hrs REAL,
    ACT_overtime_hrs REAL,
    Rest_Worked_hr REAL,
    Holiday_Worked_hr REAL,
    Comp_overtime_hrs REAL,
    Comp_rest_work_hrs REAL,
    Comp_holiday_work_hrs REAL,
    Comp_Days REAL,
    Equivalent_working_days REAL,
    Total_Payable_Days REAL,
    PRIMARY KEY (Employee_Name, Year, Month)
);

INSERT INTO Attendance_Summary (
    Employee_Name, Year, Month,
    Act_work_days, Non_Work_day,
    Act_rest_days, Net_rest_days, Act_work_rest_days,
    Act_Holiday_days, Net_Holiday_days, Act_work_holidays,
    Act_Work_hr, Stander_work_hrs, ACT_overtime_hrs,
    Rest_Worked_hr, Holiday_Worked_hr,
    Comp_overtime_hrs, Comp_rest_work_hrs, Comp_holiday_work_hrs,
    Comp_Days, Equivalent_working_days, Total_Payable_Days
)
SELECT 
    TRIM(Employee_Name), Year, Month,
    Act_work_days, Non_Work_day,
    Act_rest_days, Net_rest_days, Act_work_rest_days,
    Act_Holiday_days, Net_Holiday_days, Act_work_holidays,
    Act_Work_hr, Stander_work_hrs, ACT_overtime_hrs,
    Rest_Worked_hr, Holiday_Worked_hr,
    Comp_overtime_hrs, Comp_rest_work_hrs, Comp_holiday_work_hrs,
    Comp_Days, Equivalent_working_days, Total_Payable_Days
FROM Staging_Excel_Import
WHERE Employee_Name IS NOT NULL AND TRIM(Employee_Name) != '';
