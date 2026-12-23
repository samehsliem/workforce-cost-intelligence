-- ============================================================================
-- FILE 04: FINANCE RATE CARD, LIVE PAYOUT VIEW & LOCKED SNAPSHOT (SQLite)
-- ============================================================================

CREATE TABLE IF NOT EXISTS Finance_Rate_Card (
    Employee_Name TEXT,
    Year INT,
    Month INT,
    Agreed_Daily_Fee REAL,
    cat TEXT,
    PRIMARY KEY (Employee_Name, Year, Month)
);

-- Refresh staged months in Rate Card so corrected Positions update daily fees
DELETE FROM Finance_Rate_Card
WHERE (Year * 100 + Month) IN (
    SELECT DISTINCT (Year * 100 + Month) 
    FROM Staging_Excel_Import 
    WHERE Employee_Name IS NOT NULL AND TRIM(Employee_Name) != ''
);

INSERT INTO Finance_Rate_Card (Employee_Name, Year, Month, Agreed_Daily_Fee, cat)
SELECT 
    r.Employee_Name, 
    r.Year, 
    r.Month,
    CASE WHEN TRIM(r.Position) = 'Eng.' THEN 600.0 ELSE 400.0 END,
    l.cat
FROM HR_Roster r
LEFT JOIN Employee_Category_Lookup l 
    ON r.Employee_Name = l.Employee_Name
WHERE (r.Year * 100 + r.Month) IN (
    SELECT DISTINCT (Year * 100 + Month) 
    FROM Staging_Excel_Import 
    WHERE Employee_Name IS NOT NULL AND TRIM(Employee_Name) != ''
);

DROP VIEW IF EXISTS Live_Monthly_Fees;

CREATE VIEW Live_Monthly_Fees AS
SELECT 
    r.Employee_Name,
    r.Position,
    f.cat,
    r.Year,
    r.Month,
    a.Total_Payable_Days,
    f.Agreed_Daily_Fee,
    ROUND(a.Total_Payable_Days * f.Agreed_Daily_Fee, 2) AS Accumulated_Monthly_Pay
FROM HR_Roster r
JOIN Attendance_Summary a 
    ON r.Employee_Name = a.Employee_Name AND r.Year = a.Year AND r.Month = a.Month
JOIN Finance_Rate_Card f 
    ON r.Employee_Name = f.Employee_Name AND r.Year = f.Year AND r.Month = f.Month;

CREATE TABLE IF NOT EXISTS Monthly_Cost_Snapshot (
    Employee_Name TEXT,
    Position TEXT,
    cat TEXT,
    Year INT,
    Month INT,
    Total_Payable_Days REAL,
    Agreed_Daily_Fee REAL,
    Accumulated_Monthly_Pay REAL,
    Approved_Date TEXT,
    PRIMARY KEY (Employee_Name, Year, Month)
);

-- Refresh staged historical months if re-imported during testing
DELETE FROM Monthly_Cost_Snapshot
WHERE (Year * 100 + Month) IN (
    SELECT DISTINCT (Year * 100 + Month) 
    FROM Staging_Excel_Import 
    WHERE Employee_Name IS NOT NULL AND TRIM(Employee_Name) != ''
)
AND (Year * 100 + Month) < CAST(STRFTIME('%Y%m', 'now') AS INT);

INSERT OR IGNORE INTO Monthly_Cost_Snapshot (
    Employee_Name, Position, cat, Year, Month,
    Total_Payable_Days, Agreed_Daily_Fee, Accumulated_Monthly_Pay,
    Approved_Date
)
SELECT 
    Employee_Name, Position, cat, Year, Month,
    Total_Payable_Days, Agreed_Daily_Fee, Accumulated_Monthly_Pay,
    DATE('now') AS Approved_Date
FROM Live_Monthly_Fees
WHERE (Year * 100 + Month) < CAST(STRFTIME('%Y%m', 'now') AS INT);

SELECT * FROM Monthly_Cost_Snapshot;
