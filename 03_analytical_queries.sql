USE HospitalAnalyticsDB;
GO

-- QUERY 1: Executive KPI Summary
SELECT 
    COUNT(DISTINCT admission_id) AS Total_Admissions,
    COUNT(DISTINCT patient_id) AS Unique_Patients,
    SUM(billing_amount) AS Total_Billing_USD,
    CAST(AVG(billing_amount) AS DECIMAL(10,2)) AS Avg_Billing_Per_Case,
    CAST(AVG(length_of_stay / 60.0) AS DECIMAL(10,2)) AS Avg_LOS_Hours,
    CAST(SUM(CASE WHEN o.high_risk_followup = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS High_Risk_Rate_Pct
FROM dbo.Fact_PatientAdmissions f
JOIN dbo.Dim_Outcomes o ON f.outcome_code = o.outcome_code;

-- QUERY 2: Clinical Department Performance & Revenue Share (Window Function)
WITH DeptMetrics AS (
    SELECT 
        d.clinical_department,
        d.department_head,
        COUNT(f.admission_id) AS Admission_Count,
        SUM(f.billing_amount) AS Dept_Revenue_USD,
        AVG(f.billing_amount) AS Avg_Ticket_USD,
        AVG(f.length_of_stay / 60.0) AS Avg_LOS_Hours
    FROM dbo.Fact_PatientAdmissions f
    JOIN dbo.Dim_Departments d ON f.department_code = d.department_code
    GROUP BY d.clinical_department, d.department_head
)
SELECT 
    clinical_department,
    department_head,
    Admission_Count,
    CAST(Dept_Revenue_USD AS DECIMAL(10,2)) AS Dept_Revenue_USD,
    CAST(Avg_Ticket_USD AS DECIMAL(10,2)) AS Avg_Ticket_USD,
    CAST(Avg_LOS_Hours AS DECIMAL(10,2)) AS Avg_LOS_Hours,
    CAST(Dept_Revenue_USD * 100.0 / SUM(Dept_Revenue_USD) OVER() AS DECIMAL(5,2)) AS Revenue_Share_Pct,
    DENSE_RANK() OVER (ORDER BY Dept_Revenue_USD DESC) AS Revenue_Rank
FROM DeptMetrics
ORDER BY Dept_Revenue_USD DESC;

-- QUERY 3: Monthly Admissions & Cumulative Running Revenue
WITH MonthlyStats AS (
    SELECT 
        FORMAT(admit_date, 'yyyy-MM') AS Admit_Month,
        COUNT(admission_id) AS Monthly_Admissions,
        SUM(billing_amount) AS Monthly_Revenue,
        AVG(length_of_stay / 60.0) AS Avg_LOS_Hours
    FROM dbo.Fact_PatientAdmissions
    GROUP BY FORMAT(admit_date, 'yyyy-MM')
)
SELECT 
    Admit_Month,
    Monthly_Admissions,
    CAST(Monthly_Revenue AS DECIMAL(10,2)) AS Monthly_Revenue_USD,
    CAST(SUM(Monthly_Revenue) OVER (ORDER BY Admit_Month ROWS UNBOUNDED PRECEDING) AS DECIMAL(10,2)) AS Cumulative_Revenue_USD,
    CAST(Avg_LOS_Hours AS DECIMAL(10,2)) AS Avg_LOS_Hours
FROM MonthlyStats
ORDER BY Admit_Month;

-- QUERY 4: Severity Tier & High-Risk Follow-Up Cohort Analysis
SELECT 
    dg.severity_tier,
    o.discharge_disposition,
    COUNT(f.admission_id) AS Case_Volume,
    CAST(AVG(f.length_of_stay / 60.0) AS DECIMAL(10,2)) AS Avg_LOS_Hours,
    CAST(SUM(f.billing_amount) AS DECIMAL(10,2)) AS Total_Billed_USD
FROM dbo.Fact_PatientAdmissions f
JOIN dbo.Dim_Diagnoses dg ON f.diagnosis_code = dg.diagnosis_code
JOIN dbo.Dim_Outcomes o ON f.outcome_code = o.outcome_code
GROUP BY dg.severity_tier, o.discharge_disposition
ORDER BY Case_Volume DESC, Total_Billed_USD DESC;

-- QUERY 5: Outlier & High-Value Billing Audit (> 1.25x Average Billing)
SELECT 
    f.admission_id,
    f.admit_date,
    d.clinical_department,
    dg.clinical_diagnosis,
    dg.severity_tier,
    CAST(f.length_of_stay / 60.0 AS DECIMAL(10,2)) AS LOS_Hours,
    f.billing_amount,
    o.discharge_disposition
FROM dbo.Fact_PatientAdmissions f
JOIN dbo.Dim_Departments d ON f.department_code = d.department_code
JOIN dbo.Dim_Diagnoses dg ON f.diagnosis_code = dg.diagnosis_code
JOIN dbo.Dim_Outcomes o ON f.outcome_code = o.outcome_code
WHERE f.billing_amount > (SELECT AVG(billing_amount) * 1.25 FROM dbo.Fact_PatientAdmissions)
ORDER BY f.billing_amount DESC;
