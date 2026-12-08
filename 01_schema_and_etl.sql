/* ============================================================================
   PROJECT: Hospital Patient Admissions & Revenue Analytics
   AUTHOR:  Aspiring Data Analyst Portfolio
   ENGINE:  Microsoft SQL Server (T-SQL)
   FILE:    01_schema_and_etl.sql
   DESCRIPTION: Creates normalized star-schema tables (Fact & Dimensions),
                loads hospital patient records, and performs data validation.
============================================================================ */

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'HospitalAnalyticsDB')
BEGIN
    CREATE DATABASE HospitalAnalyticsDB;
END
GO

USE HospitalAnalyticsDB;
GO

-- Drop existing tables if re-running script
DROP TABLE IF EXISTS dbo.Fact_PatientAdmissions;
DROP TABLE IF EXISTS dbo.Dim_Departments;
DROP TABLE IF EXISTS dbo.Dim_Diagnoses;
DROP TABLE IF EXISTS dbo.Dim_Outcomes;
GO

-- 1. Dimension Table: Clinical Departments
CREATE TABLE dbo.Dim_Departments (
    department_code         VARCHAR(25) PRIMARY KEY,
    clinical_department     VARCHAR(50) NOT NULL,
    department_head         VARCHAR(60) NOT NULL,
    ward_location           VARCHAR(50) NOT NULL,
    standard_daily_rate_usd DECIMAL(10,2) NOT NULL
);

-- 2. Dimension Table: ICD-10 Diagnoses
CREATE TABLE dbo.Dim_Diagnoses (
    diagnosis_code      VARCHAR(25) PRIMARY KEY,
    icd10_code          VARCHAR(15) NOT NULL,
    clinical_diagnosis  VARCHAR(100) NOT NULL,
    severity_tier       VARCHAR(20) NOT NULL
);

-- 3. Dimension Table: Discharge Outcomes
CREATE TABLE dbo.Dim_Outcomes (
    outcome_code          VARCHAR(25) PRIMARY KEY,
    discharge_disposition VARCHAR(50) NOT NULL,
    care_pathway          VARCHAR(60) NOT NULL,
    high_risk_followup    VARCHAR(5)  NOT NULL
);

-- 4. Fact Table: Patient Admissions
CREATE TABLE dbo.Fact_PatientAdmissions (
    admission_id    VARCHAR(20) PRIMARY KEY,
    patient_id      VARCHAR(20) NOT NULL,
    admit_date      DATE        NOT NULL,
    discharge_date  DATE        NOT NULL,
    department_code VARCHAR(25) NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Departments(department_code),
    diagnosis_code  VARCHAR(25) NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Diagnoses(diagnosis_code),
    length_of_stay  INT         NOT NULL CHECK (length_of_stay > 0), -- Recorded in minutes
    outcome_code    VARCHAR(25) NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Outcomes(outcome_code),
    billing_amount  DECIMAL(10,2) NOT NULL CHECK (billing_amount >= 0)
);
GO

-- Bulk Insert Commands (Update file path to local repository directory)
/*
BULK INSERT dbo.Dim_Departments FROM 'C:\Portfolio\data\dim_departments.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

BULK INSERT dbo.Dim_Diagnoses FROM 'C:\Portfolio\data\dim_diagnoses.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

BULK INSERT dbo.Dim_Outcomes FROM 'C:\Portfolio\data\dim_outcomes.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

BULK INSERT dbo.Fact_PatientAdmissions FROM 'C:\Portfolio\data\hospital_patient_records_raw.csv'
WITH (FIRSTROW = 3, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
*/
GO
