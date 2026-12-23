-- ============================================================================
-- FILE 01: EMPLOYEE CATEGORY MASTER (PK: Employee_Name)
-- ============================================================================

-- 1. CREATE MASTER LOOKUP TABLE (Primary Key: Employee_Name)
CREATE TABLE IF NOT EXISTS Employee_Category_Lookup (
    Employee_Name TEXT,
    cat TEXT NOT NULL DEFAULT 'DEFAULT' CHECK (cat IN ('DEFAULT', 'EA', 'EB', 'EC', 'ED', 'TA', 'TB', 'TC', 'TD')),
    PRIMARY KEY (Employee_Name)
);


-- 2. AUTO-INSERT NEW RECORDS FROM Staging_Excel_Import WITH 'DEFAULT'

INSERT OR IGNORE INTO Employee_Category_Lookup (Employee_Name, cat)
SELECT DISTINCT 
    TRIM(s.Employee_Name),
    'DEFAULT'
FROM Staging_Excel_Import s
WHERE s.Employee_Name IS NOT NULL 
  AND TRIM(s.Employee_Name) != '';
  

-- 3. SHOW ROWS STILL SET TO 'DEFAULT' THAT NEED MANUAL ASSIGNMENT 
SELECT 
    Employee_Name,
    cat,
    '⚠️ PLEASE CATEGORIZE FIRST BEFORE STEP 2' AS Action_Required
FROM Employee_Category_Lookup 
WHERE cat = 'DEFAULT' 
ORDER BY Employee_Name;

SELECT * 
FROM Employee_Category_Lookup 
ORDER BY Employee_Name;
