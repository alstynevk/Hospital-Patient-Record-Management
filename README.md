# Hospital Patient Admissions & Revenue Analytics Portfolio
**End-to-End Healthcare Data Analytics Project | MS SQL Server (T-SQL) • MS Excel (VLOOKUP/HLOOKUP) • Power BI**

![Power BI Dashboard](screenshots/03_powerbi_executive_dashboard.png)

## 1. Executive Summary & Business Problem
Hospital operations teams require visibility into departmental billing distribution, average patient length of stay (LOS), and post-discharge readmission risks. Using the **Hospital Patient Records** dataset (`N = 25` admissions across 6 clinical divisions from Jan–Sep 2026), this repository demonstrates a complete analytics workflow:
1. **Relational Data Modeling & ETL (MS SQL Server):** Normalized raw clinical extracts into a 4-table Star Schema (`Fact_PatientAdmissions` + `Dim_Departments`, `Dim_Diagnoses`, `Dim_Outcomes`) and authored T-SQL analytical queries using CTEs, `DENSE_RANK()`, and running-total window functions.
2. **Spreadsheet Automation & Lookup Modeling (MS Excel):** Built an interactive multi-tab workbook utilizing dynamic `VLOOKUP` and `HLOOKUP` formulas, conditional formatting, and automated summary charts.
3. **Interactive Business Intelligence (Power BI):** Designed a KPI-driven executive dashboard backed by custom DAX measures and Power Query transformations.

---

## 2. Key Analytical Findings (Verified Metrics)
* **Total Admissions & Patient Volume:** `25` unique admissions (`25` distinct patients) generating **`$2,325.00`** in total billed revenue (`$93.00` average billing per encounter).
* **Top Revenue-Generating Department:** **General Medicine** led total billing at **`$436.50` (`18.8%` share)** with the highest average ticket (`$109.13`) and longest average stay (`34.54 hrs`), followed closely by **Neurology** (`$403.50`, `17.4%`) and **Cardiology** (`$402.50`, `17.3%`).
* **Operational Peak:** Admissions and billing peaked in **June 2026** (`$390.00` monthly billing; `38.37 hrs` average LOS), driven by higher-acuity cases (`ADM-1023` at `$178.50` and `55.47 hrs`).
* **Post-Discharge Risk Profile:** **`40.0%`** (`10 of 25` cases) required high-risk follow-up care pathways (`Readmission Flagged` or `Transferred - Rehab`).

---

## 3. Repository Structure
```text
hospital-patient-analytics-portfolio/
├── README.md                                          # Project documentation & insights
├── data/
│   ├── hospital_patient_records_raw.csv               # Original hospital sample extract
│   ├── hospital_patient_records_cleaned.csv           # Cleaned & enriched analytical dataset
│   ├── dim_departments.csv                            # Clinical department master lookup
│   ├── dim_diagnoses.csv                              # ICD-10 diagnosis & severity lookup
│   └── dim_outcomes.csv                               # Discharge disposition & risk lookup
├── sql/
│   ├── 01_schema_and_etl.sql                          # DDL Star Schema & BULK INSERT scripts
│   ├── 02_seed_data.sql                               # Executable T-SQL INSERT statements
│   └── 03_analytical_queries.sql                      # CTEs, Window Functions & KPI queries
├── excel/
│   └── Hospital_Patient_Analytics_VLOOKUP_HLOOKUP.xlsx # 4-tab Excel workbook with live formulas
├── powerbi/
│   ├── DAX_Measures_and_DataModel.dax                 # Production DAX KPI & Time-Intelligence measures
│   └── PowerQuery_ETL.m                               # M-script data transformation pipeline
└── screenshots/
    ├── 01_mssql_ssms_execution.png                    # MS SQL Server Management Studio query & results
    ├── 02_excel_vlookup_hlookup_workbook.png          # Excel VLOOKUP/HLOOKUP formula & dashboard view
    └── 03_powerbi_executive_dashboard.png             # Power BI executive report & DAX visuals
```

---

## 4. Tool-by-Tool Implementation Highlights

### A. MS SQL Server (SSMS / T-SQL)
* Enforced referential integrity with primary/foreign keys and `CHECK` constraints (`length_of_stay > 0`, `billing_amount >= 0`).
* Implemented `SUM() OVER()` for cumulative monthly revenue tracking and `DENSE_RANK() OVER()` for department revenue ranking.

![SSMS Execution](screenshots/01_mssql_ssms_execution.png)

### B. MS Excel (`VLOOKUP`, `HLOOKUP` & Dynamic Dashboard)
* **`VLOOKUP` Enrichment:** Mapped anonymized codes (`department_70`, `diagnosis_63`, `outcome_49`) to clinical division names, attending department heads, ICD-10 diagnoses, and follow-up flags.
* **`HLOOKUP` Acuity Matrix:** Dynamically retrieved severity multipliers (`1.00x` to `2.10x`) and target max LOS benchmarks from a horizontal reference matrix (`A33:E35`).
* **Interactive Record Inspector:** Built a single-cell lookup tool (`ADM-1023`) combining `VLOOKUP` and `HLOOKUP` for instant case auditing.

![Excel Workbook](screenshots/02_excel_vlookup_hlookup_workbook.png)

### C. Power BI & DAX
* Modeled a 1-to-Many Star Schema connecting `Fact_PatientAdmissions` to three dimension tables.
* Authored 11 reusable DAX measures including `High-Risk Follow-Up Rate (%)`, `Cumulative Billing ($)`, and `Department Revenue Rank`.

---

## 5. How to Reproduce Locally
1. **SQL Server:** Open `sql/01_schema_and_etl.sql`, `sql/02_seed_data.sql`, and `sql/03_analytical_queries.sql` in SSMS and press `F5` to execute.
2. **Excel:** Open `excel/Hospital_Patient_Analytics_VLOOKUP_HLOOKUP.xlsx` in Microsoft Excel and test different Admission IDs (`ADM-1000` to `ADM-1024`) in the `HLOOKUP_Interactive_Finder` tab.
3. **Power BI:** Load the CSVs in `data/` into Power BI Desktop, apply `powerbi/PowerQuery_ETL.m`, and paste the measures from `powerbi/DAX_Measures_and_DataModel.dax`.
