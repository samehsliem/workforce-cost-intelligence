# Workforce Cost Intelligence & Contractor-to-FTE Optimization Pipeline

An end-to-end **Data Engineering & Workforce Analytics** case study that transforms unstructured plant attendance spreadsheets into a normalized **SQLite Data Warehouse**, enforces automated data-quality and payroll-governance guardrails, and delivers executive visualizations to guide **Contractor-to-FTE (Full-Time Equivalent)** conversion decisions.

> **Domain & Data Privacy Note:** This project is modeled on a real-world overseas technical assistance and plant maintenance operation supervised by an Engineering Manager with 30+ years of industrial leadership experience. All contractor names, attendance logs, and daily fee rates in this repository are **100% synthetic/anonymized** for demonstration and portfolio purposes.

---

## 1. Executive Summary & Business Impact

Industrial plants relying on outsourced engineers (`Eng.`) and technicians (`Tech.`) often struggle with manual spreadsheet tracking, inconsistent overtime multipliers, invalidated contractor classifications, and blind spots around chronic overtime spend.

* **Scale Analyzed:** 11 accounting periods (`2026-01` to `2026-11`), **421 active contractor-month records**, and **83 unique contractors**.
* **Total Workforce Volume:** **56,344.0 worked hours** and **3,966,000 EGP** in total contractor expenditure.
* **Key Strategic Finding:** While Technicians represent **61.4% of active headcount** (51 of 83) and **55.15% of worked hours**, Engineers account for **54.81% of total budget spend** (`2,173,800 EGP` at `600 EGP/day` vs. `1,792,200 EGP` at `400 EGP/day`). High-demand specialists across both groups consistently exceed `100+` weighted extra hours—identifying clear candidates for cost-saving **Full-Time Equivalent (FTE)** conversion.

---

## 2. Iterative Engineering Evolution

This pipeline was built across **four structured engineering stages**:

* **Stage 1 — Initial Prototype (`notebooks/00_basic  prototype .ipynb`):** A historical first-trial notebook built on a single monthly sheet to reverse-engineer the plant's right-to-left (RTL) Excel layout. Preserved in the repository to document iterative problem-solving—including early calculation quirks (such as a `1.25x` overtime test and double-counting worked rest/holiday days) that directly motivated the Stage 2 production refactor.
* **Stage 2 — Production Batch ETL (`notebooks/01_batch_attendance_etl.ipynb`):** A portable, dynamic Python pipeline (`pandas` + `openpyxl` + `sqlite3`) that ingests all 11 monthly timesheets, standardizes bilingual headers, eliminates rest/holiday double-counting, applies exact labor multipliers (`1.20x` regular overtime, `1.50x` rest-day work, `2.00x` holiday work), exports audited monthly Excel workbooks, and stages the unified dataset into SQLite (`Staging_Excel_Import`).
* **Stage 3 — Relational Data Warehouse & Governance (`sql/01`–`08`):** An 8-stage SQLite analytical pipeline featuring automated data-quality gates, immutable raw archiving, normalized HR and attendance tables, rate-card snapshots, and multi-tier FTE nomination scoring views.
* **Stage 4 — Executive Analytics & Visual Reporting (`notebooks/workforce_analytics_charts.ipynb`):** A Python (`matplotlib`) reporting notebook connected directly to the SQLite analytical views to generate high-resolution executive charts and ranked FTE candidate tables.

---

## 3. End-to-End Architecture

```mermaid
flowchart TD
    A["Raw Plant Timesheets<br/>(data/attendance_inputs/*.xlsx)"] --> B["Stage 2: Batch ETL Notebook<br/>(notebooks/01_batch_attendance_etl.ipynb)"]
    B --> C["Audited Monthly Workbooks<br/>(data/attendance_output/*.xlsx)"]
    B --> D[("SQLite Staging Table<br/>Staging_Excel_Import")]

    D --> E["SQL 01: Category Master<br/>(Employee_Category_Lookup)"]
    E --> F["SQL 02: Data Quality Gate & Archive<br/>(Raw_Timesheet_Archive)"]
    F --> G["SQL 03: Normalized Core Tables<br/>(HR_Roster & Attendance_Summary)"]
    G --> H["SQL 04: Finance Rate Card & Snapshot<br/>(Live_Monthly_Fees & Monthly_Cost_Snapshot)"]

    H --> I["SQL 05–08: Executive Analytical Views<br/>(Utilization, Specialty Share, Rankings & FTE Tiers)"]
    I --> J["Stage 4: Analytics Dashboard<br/>(notebooks/workforce_analytics_charts.ipynb)"]
    J --> K["High-Res Executive Charts<br/>(data/charts_output/*.png)"]
```

---

## 4. Data Engineering & Governance Guardrails

Designed from a real operational management perspective, the warehouse enforces five practical controls:

1. **Dynamic RTL Excel Ingestion:** Automatically skips multi-row plant headers, strips trailing whitespace (`"eng "` → `"Eng."`), dynamically detects 28-, 30-, or 31-day months, and parses mixed daily shift codes (`8h`, `10h`, `R`, `8R`, `H`, `8H`).
2. **Automated Pre-Load Audit Gate (`sql/02_audit_and_raw_archive.sql`):** Blocks invalid `Position` values, flags missing `م/` prefixes on engineer names, detects duplicate employee-month rows, and alerts on uncategorized (`DEFAULT`) newcomers before archiving raw records into `Raw_Timesheet_Archive`.
3. **Intentional `'DEFAULT'` Trial Evaluation Override:** Newly onboarded contractors are automatically registered with `cat = 'DEFAULT'` in `Employee_Category_Lookup`. While `sql/02` raises a validation warning, management can intentionally bypass remediation during an initial trial period so the pipeline still tracks hours, cost, and utilization before assigning a permanent specialty (`EA–ED` or `TA–TD`).
4. **Inactive Contractor Headcount Protection (`WHERE Total_Payable_Days > 0`):** `HR_Roster` retains contractors across periods even after departure to preserve historical audit traceability, while all downstream analytical views (`sql/05`–`08`) filter `WHERE m.Total_Payable_Days > 0` so departed contractors with zero payable days never inflate active headcount or skew utilization averages.
5. **Controlled Closed-Period Refresh (`sql/04_finance_rate_card_and_snapshot.sql`):** Cleanly refreshes closed accounting periods (`Year * 100 + Month < current YYYYMM`) when historical timesheet adjustments are re-staged while excluding open/future periods from `Monthly_Cost_Snapshot`.

---

## 5. Key Analytical Results (2026-01 to 2026-11)

| Position | Active Headcount | Total Worked Hours | Hours Share | Total Cost (EGP) | Budget Share | Agreed Daily Rate |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Engineers (`Eng.`)** | 32 | 25,268.0 hrs | 44.85% | 2,173,800 EGP | 54.81% | 600 EGP / day |
| **Technicians (`Tech.`)** | 51 | 31,076.0 hrs | 55.15% | 1,792,200 EGP | 45.19% | 400 EGP / day |
| **Total Plant** | **83** | **56,344.0 hrs** | **100.0%** | **3,966,000 EGP** | **100.0%** | — |

### Visual Outputs (`assets/charts_output/`)

1. **Position & Specialty Contribution:** Nested donut comparing worked-hour and budget shares across engineering (EA–ED) and technical (TA–TD) roles.
2. **Monthly Cost & Payable Days Trend:** Dual-axis chart tracking monthly spend (peaking at **459,080 EGP** in October 2026) and payable days.
3. **Top Overtime & FTE Nomination Candidates:** Ranking of the top 12 contractors by weighted extra hours, led by **إسلام سالم محمود (117.6 hrs)** and **رامي رفعت إبراهيم (114.4 hrs)**.

![Position & Specialty Contribution](assets/charts_output/01_position_category_nested_donut.png)
![Monthly Cost & Payable Days Trend](assets/charts_output/02_monthly_cost_and_payable_days.png)
![Top FTE Nomination Candidates](assets/charts_output/03_top_fte_nomination_candidates.png)



---

## 6. Repository Structure

```text
workforce-cost-intelligence/
├── data/
│   ├── attendance_inputs/             # Raw monthly plant timesheets (2026-01 to 2026-11)
│   ├── attendance_output/             # Audited Excel outputs generated by Stage 2 ETL
│   ├── charts_output/                 # High-resolution PNG charts generated by Stage 4
│   └── outsourcing_portfolio.db       # Demonstration SQLite database
├── assets/
│   ├── exported_data/                 # Sample CSV & SQL exports from Python and SQLite views
│   └── Screenshots/                   # DBeaver query verification & Jupyter output snapshots
├── notebooks/
│   ├── 00_basic  prototype .ipynb     # Stage 1: Historical single-month prototype
│   ├── 01_batch_attendance_etl.ipynb  # Stage 2: Production batch ETL & SQLite loader
│   └── workforce_analytics_charts.ipynb # Stage 4: Executive visualization dashboard
├── sql/
│   ├── 00_Reset_Old_Schema.sql        # Utility script to reset database objects
│   ├── 01_employee_category_master.sql
│   ├── 02_audit_and_raw_archive.sql
│   ├── 03_hr_roster_and_attendance_summary.sql
│   ├── 04_finance_rate_card_and_snapshot.sql
│   ├── 05_plant_utilization_and_budget.sql
│   ├── 06_specialty_category_breakdown.sql
│   ├── 07_individual_category_share_and_ranking.sql
│   └── 08_fte_nomination_analysis.sql
└── README.md
```

---

## 7. Quick-Start Execution Guide

1. **Install Python Dependencies:**
   ```bash
   pip install pandas openpyxl matplotlib jupyter
   ```
2. **Run Batch ETL & Stage Data to SQLite:**
   Open and run all cells in `notebooks/01_batch_attendance_etl.ipynb`. This processes all `.xlsx` files in `data/attendance_inputs/`, writes audited workbooks to `data/attendance_output/`, and populates `Staging_Excel_Import` in `data/outsourcing_portfolio.db`.
3. **Execute the SQLite Warehouse Pipeline:**
   Connect to `data/outsourcing_portfolio.db` (via DBeaver or `sqlite3`) and execute `sql/01_employee_category_master.sql` through `sql/08_fte_nomination_analysis.sql` in sequential order. *(Review any data-quality alerts in `sql/02` before proceeding to `sql/03`.)*
4. **Generate Visual Dashboards:**
   Open and run all cells in `notebooks/workforce_analytics_charts.ipynb` to render the executive charts into `data/charts_output/` and display the ranked FTE nomination table.
