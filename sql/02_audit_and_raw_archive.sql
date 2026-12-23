-- ============================================================================
-- FILE 02: UNIFIED DATA QUALITY & CATEGORY AUDIT + RAW ARCHIVE (SQLite)
-- ============================================================================
-- PURPOSE:
--   Validates both Python-imported Excel rows AND Employee_Category_Lookup
--   before archiving staged months using the updated Act / Net / Comp schema.
-- ============================================================================

-- 1. ROW-LEVEL EXCEL & CATEGORY AUDIT
SELECT 
    s.Year,
    s.Month,
    s.Employee_Name,
    s.Position,
    l.cat AS Assigned_Cat,
    s.Total_Payable_Days,
    CASE 
        WHEN s.Employee_Name IS NULL OR TRIM(CAST(s.Employee_Name AS TEXT)) = '' 
            THEN 'Error: Missing Name'
        WHEN s.Position IS NULL OR TRIM(CAST(s.Position AS TEXT)) = '' 
            THEN 'Error: Missing Position Entry for ' || TRIM(s.Employee_Name) || ' (Please insert Eng. or Tech.)'
        WHEN TYPEOF(s.Position) != 'text' OR TRIM(CAST(s.Position AS TEXT)) GLOB '*[0-9]*'
            THEN 'Error: Invalid Position "' || TRIM(CAST(s.Position AS TEXT)) || '" for ' || TRIM(s.Employee_Name) || ' (Must be Eng. or Tech.)'
        WHEN LOWER(TRIM(CAST(s.Position AS TEXT), ' .')) NOT IN ('eng', 'tech')
            THEN 'Error: Undefined Position "' || TRIM(CAST(s.Position AS TEXT)) || '" for ' || TRIM(s.Employee_Name) || ' (Must be Eng. or Tech.)'
        WHEN TRIM(s.Employee_Name) LIKE 'م/%' AND LOWER(TRIM(CAST(s.Position AS TEXT), ' .')) != 'eng'
            THEN 'Warning: Title Prefix (م/) vs Position Mismatch'
        WHEN l.Employee_Name IS NULL
            THEN 'Error: Newcomer Missing in File 01 Category Master (' || TRIM(s.Employee_Name) || ')'
        WHEN (LOWER(TRIM(CAST(s.Position AS TEXT), ' .')) = 'eng'  AND l.cat NOT IN ('EA', 'EB', 'EC', 'ED'))
          OR (LOWER(TRIM(CAST(s.Position AS TEXT), ' .')) = 'tech' AND l.cat NOT IN ('TA', 'TB', 'TC', 'TD'))
            THEN 'Error: Position (' || TRIM(s.Position) || ') vs Category (' || l.cat || ') Family Mismatch'
        WHEN ROUND(COALESCE(s.Equivalent_working_days, 0) + COALESCE(s.Comp_Days, 0), 2) 
             != ROUND(COALESCE(s.Total_Payable_Days, 0), 2) 
            THEN 'Error: Payable Days Math Mismatch'
        ELSE 'OK'
    END AS Audit_Status
FROM Staging_Excel_Import s
LEFT JOIN Employee_Category_Lookup l 
    ON TRIM(s.Employee_Name) = l.Employee_Name
WHERE CASE 
        WHEN s.Employee_Name IS NULL OR TRIM(CAST(s.Employee_Name AS TEXT)) = '' THEN 1
        WHEN s.Position IS NULL OR TRIM(CAST(s.Position AS TEXT)) = '' THEN 1
        WHEN TYPEOF(s.Position) != 'text' OR TRIM(CAST(s.Position AS TEXT)) GLOB '*[0-9]*' THEN 1
        WHEN LOWER(TRIM(CAST(s.Position AS TEXT), ' .')) NOT IN ('eng', 'tech') THEN 1
        WHEN TRIM(s.Employee_Name) LIKE 'م/%' AND LOWER(TRIM(CAST(s.Position AS TEXT), ' .')) != 'eng' THEN 1
        WHEN l.Employee_Name IS NULL THEN 1
        WHEN (LOWER(TRIM(CAST(s.Position AS TEXT), ' .')) = 'eng'  AND l.cat NOT IN ('EA', 'EB', 'EC', 'ED'))
          OR (LOWER(TRIM(CAST(s.Position AS TEXT), ' .')) = 'tech' AND l.cat NOT IN ('TA', 'TB', 'TC', 'TD')) THEN 1
        WHEN ROUND(COALESCE(s.Equivalent_working_days, 0) + COALESCE(s.Comp_Days, 0), 2) 
             != ROUND(COALESCE(s.Total_Payable_Days, 0), 2) THEN 1
        ELSE 0
      END = 1;

-- 2. DUPLICATE EMPLOYEE CHECK (SAME MONTH)
SELECT 
    Year,
    Month,
    TRIM(Employee_Name) AS Employee_Name,
    COUNT(*) AS Times_Listed,
    'Error: Duplicate Employee in Same Month' AS Audit_Status
FROM Staging_Excel_Import
WHERE Employee_Name IS NOT NULL AND TRIM(Employee_Name) != ''
GROUP BY TRIM(Employee_Name), Year, Month
HAVING COUNT(*) > 1;

-- 3. QUICK LIST OF NEWCOMERS TO COPY INTO FILE 01 (IF ANY)
SELECT DISTINCT 
    TRIM(s.Employee_Name) AS Employee_Name,
    s.Position,
    'Add to File 01 INSERT list' AS Action_Required
FROM Staging_Excel_Import s
LEFT JOIN Employee_Category_Lookup l 
    ON TRIM(s.Employee_Name) = l.Employee_Name
WHERE s.Employee_Name IS NOT NULL 
  AND TRIM(s.Employee_Name) != ''
  AND l.Employee_Name IS NULL;

-- ============================================================================
-- STOP HERE IF QUERIES 1, 2, OR 3 RETURN ANY ROWS!
-- ============================================================================

-- 4. REBUILD ARCHIVE TABLE WITH NEW SCHEMA
DROP TABLE IF EXISTS Raw_Timesheet_Archive;

CREATE TABLE Raw_Timesheet_Archive AS 
SELECT *, CURRENT_TIMESTAMP AS Archived_At 
FROM Staging_Excel_Import
WHERE Employee_Name IS NOT NULL 
  AND TRIM(Employee_Name) != '';
