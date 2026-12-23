-- ============================================================================
-- FILE 00: ONE-TIME SCHEMA RESET (Run ONCE when migrating old DB, then keep zipped)
-- ============================================================================
DROP VIEW IF EXISTS FTE_Nomination_Analysis;
DROP VIEW IF EXISTS Plant_Individual_Nominees;
DROP VIEW IF EXISTS Plant_Position_Category_Summary;
DROP VIEW IF EXISTS Plant_Utilization_And_Budget;
DROP VIEW IF EXISTS Live_Monthly_Fees;

DROP TRIGGER IF EXISTS trg_lock_employee_cat_update;
DROP TRIGGER IF EXISTS trg_lock_employee_cat_delete;

DROP TABLE IF EXISTS Monthly_Cost_Snapshot;
DROP TABLE IF EXISTS Finance_Rate_Card;
DROP TABLE IF EXISTS Attendance_Summary;
DROP TABLE IF EXISTS HR_Roster;
DROP TABLE IF EXISTS Raw_Timesheet_Archive;
DROP TABLE IF EXISTS Employee_Category_Lookup;
