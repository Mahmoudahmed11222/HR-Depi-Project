-- 05_analysis_questions.sql : Week-2 analysis questions. Run each block on its own (select it, press Execute).
-- Tag meaning: [REAL] = built on the original data ; [SIMULATED] = built on generated columns (label it 'Simulated' in the report).
USE HR_Analysis;
GO

-- ================================================================
-- Q1a  [REAL]  Overall attrition rate (16.1%)
-- ================================================================
SELECT COUNT(*) AS Employees, SUM(Attrition_Flag) AS Leavers,
       CAST(100.0 * SUM(Attrition_Flag) / COUNT(*) AS DECIMAL(5,1)) AS Attrition_Pct
FROM dbo.vw_Employee;

-- ================================================================
-- Q1b  [REAL]  Attrition by department [Sales : 20.6%],[HR : 19.0%], [Technology : 13.8%].
-- ================================================================
SELECT Department, COUNT(*) AS Employees, SUM(Attrition_Flag) AS Leavers,
       CAST(100.0 * SUM(Attrition_Flag) / COUNT(*) AS DECIMAL(5,1)) AS Attrition_Pct
FROM dbo.vw_Employee GROUP BY Department ORDER BY Attrition_Pct DESC;

-- ================================================================
-- Q2   [REAL]  Is OverTime related to attrition? [Yes : 30.5%], [No : 10.4%].
-- ================================================================
SELECT OverTime, COUNT(*) AS Employees, SUM(Attrition_Flag) AS Leavers,
       CAST(100.0 * SUM(Attrition_Flag) / COUNT(*) AS DECIMAL(5,1)) AS Attrition_Pct
FROM dbo.vw_Employee GROUP BY OverTime ORDER BY Attrition_Pct DESC;

-- ================================================================
-- Q3a  [REAL]  Attrition by tenure band. ["0-2" : 29.7%],["3-5" : 15.1%],["6-10" : 5.5%] 
-- ================================================================
SELECT Tenure_Band, COUNT(*) AS Employees, SUM(Attrition_Flag) AS Leavers,
       CAST(100.0 * SUM(Attrition_Flag) / COUNT(*) AS DECIMAL(5,1)) AS Attrition_Pct
FROM dbo.vw_Employee GROUP BY Tenure_Band, Tenure_Band_Order ORDER BY Tenure_Band_Order;

-- ================================================================
-- Q3b  [REAL]  Attrition by salary band. ["<50K : 24.7%],["50K-100K" : 24.7%],["100K-200K" : 24.7%],["200K+" : 24.7%].
-- ================================================================
SELECT Salary_Band, COUNT(*) AS Employees, SUM(Attrition_Flag) AS Leavers,
       CAST(100.0 * SUM(Attrition_Flag) / COUNT(*) AS DECIMAL(5,1)) AS Attrition_Pct
FROM dbo.vw_Employee GROUP BY Salary_Band, Salary_Band_Order ORDER BY Salary_Band_Order;

-- ================================================================
-- Q4   [SIMULATED]  Headcount, hires, leavers and attrition rate per year (termination dates are generated)
-- ================================================================
WITH Yrs AS (
    SELECT [Year], MIN([Date]) AS YearStart, MAX([Date]) AS YearEnd
    FROM dbo.Dim_Date WHERE [Year] BETWEEN 2013 AND 2022 GROUP BY [Year]
), HC AS (
    SELECT y.[Year],
      (SELECT COUNT(*) FROM dbo.vw_Employee e WHERE e.HireDate < y.YearStart
         AND (e.TerminationDate IS NULL OR e.TerminationDate >= y.YearStart)) AS Start_HC,
      (SELECT COUNT(*) FROM dbo.vw_Employee e WHERE e.HireDate BETWEEN y.YearStart AND y.YearEnd) AS Hires,
      (SELECT COUNT(*) FROM dbo.vw_Employee e WHERE e.TerminationDate BETWEEN y.YearStart AND y.YearEnd) AS Leavers,
      (SELECT COUNT(*) FROM dbo.vw_Employee e WHERE e.HireDate <= y.YearEnd
         AND (e.TerminationDate IS NULL OR e.TerminationDate > y.YearEnd)) AS End_HC
    FROM Yrs y
)
SELECT [Year], Start_HC, Hires, Leavers, End_HC,
       CAST(100.0 * Leavers / NULLIF((Start_HC + End_HC) / 2.0, 0) AS DECIMAL(5,1)) AS Attrition_Pct
FROM HC ORDER BY [Year];

-- ================================================================
-- Q5   [SIMULATED]  Voluntary vs involuntary attrition and reasons (reasons are generated)
-- ================================================================
SELECT Termination_Type, Termination_Reason, COUNT(*) AS Leavers,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,1)) AS Pct_Of_Leavers
FROM dbo.vw_Employee WHERE Attrition_Flag = 1
GROUP BY Termination_Type, Termination_Reason ORDER BY Termination_Type, Leavers DESC;

-- ================================================================
-- Q6   [SIMULATED]  Managers with the highest team attrition (manager assignment is generated)
-- ================================================================
SELECT TOP 10 ManagerID, Manager_Name, COUNT(*) AS Team_Size, SUM(Attrition_Flag) AS Leavers,
       CAST(100.0 * SUM(Attrition_Flag) / COUNT(*) AS DECIMAL(5,1)) AS Attrition_Pct
FROM dbo.vw_Employee WHERE ManagerID IS NOT NULL
GROUP BY ManagerID, Manager_Name HAVING COUNT(*) >= 10 ORDER BY Attrition_Pct DESC;

-- ================================================================
-- Q7a  [REAL]  Age group vs job satisfaction (average per employee first)
-- ================================================================
WITH EmpSat AS (
    SELECT EmployeeID, AVG(1.0 * JobSatisfaction) AS Avg_Job_Sat
    FROM dbo.Fact_PerformanceReview GROUP BY EmployeeID
)
SELECT e.Age_Group, COUNT(*) AS Employees, CAST(AVG(s.Avg_Job_Sat) AS DECIMAL(4,2)) AS Avg_Job_Satisfaction
FROM dbo.vw_Employee e JOIN EmpSat s ON s.EmployeeID = e.EmployeeID
GROUP BY e.Age_Group, e.Age_Group_Order ORDER BY e.Age_Group_Order;

-- ================================================================
-- Q7b  [REAL]  Pearson correlation between age and job satisfaction
-- ================================================================
WITH XY AS (
    SELECT CAST(e.Age AS FLOAT) AS x, AVG(1.0 * f.JobSatisfaction) AS y
    FROM dbo.vw_Employee e JOIN dbo.Fact_PerformanceReview f ON f.EmployeeID = e.EmployeeID
    GROUP BY e.EmployeeID, e.Age
)
SELECT CAST((COUNT(*) * SUM(x*y) - SUM(x) * SUM(y)) /
       (SQRT(COUNT(*) * SUM(x*x) - SQUARE(SUM(x))) * SQRT(COUNT(*) * SUM(y*y) - SQUARE(SUM(y)))) AS DECIMAL(6,3)) AS Pearson_r
FROM XY;

-- ================================================================
-- Q8   [REAL]  Satisfaction and work-life balance by department
-- ================================================================
SELECT e.Department, CAST(AVG(r.Avg_Satisfaction) AS DECIMAL(4,2)) AS Avg_Satisfaction,
       CAST(AVG(1.0*r.WorkLifeBalance) AS DECIMAL(4,2)) AS Avg_WorkLifeBalance
FROM dbo.vw_Review r JOIN dbo.vw_Employee e ON e.EmployeeID = r.EmployeeID
GROUP BY e.Department ORDER BY Avg_Satisfaction DESC;

-- ================================================================
-- Q9   [REAL]  Self rating vs manager rating by department
-- ================================================================
SELECT e.Department, CAST(AVG(1.0*r.SelfRating) AS DECIMAL(4,2)) AS Avg_Self,
       CAST(AVG(1.0*r.ManagerRating) AS DECIMAL(4,2)) AS Avg_Manager,
       CAST(AVG(1.0*r.Rating_Gap) AS DECIMAL(4,2)) AS Avg_Gap
FROM dbo.vw_Review r JOIN dbo.vw_Employee e ON e.EmployeeID = r.EmployeeID
GROUP BY e.Department ORDER BY Avg_Gap DESC;

-- ================================================================
-- Q10  [REAL]  Training utilization by department (values over 100% are flagged data-quality cases)
-- ================================================================
SELECT e.Department, CAST(AVG(r.Training_Utilization_Pct) AS DECIMAL(6,1)) AS Avg_Utilization_Pct,
       CAST(100.0 * SUM(CASE WHEN r.Training_Utilization_Pct > 100 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS Pct_Reviews_Over_100
FROM dbo.vw_Review r JOIN dbo.vw_Employee e ON e.EmployeeID = r.EmployeeID
GROUP BY e.Department;

-- ================================================================
-- Q11  [REAL]  Median salary per job role
-- ================================================================
SELECT DISTINCT JobRole, Job_Level, COUNT(*) OVER (PARTITION BY JobRole) AS Employees,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Salary) OVER (PARTITION BY JobRole) AS Median_Salary
FROM dbo.vw_Employee ORDER BY Median_Salary DESC;

-- ================================================================
-- Q12  [REAL]  Gender pay gap inside the same job role (small groups mislead: read the counts)
-- ================================================================
SELECT JobRole,
       SUM(CASE WHEN Gender = 'Female' THEN 1 ELSE 0 END) AS Female_Count,
       SUM(CASE WHEN Gender = 'Male'   THEN 1 ELSE 0 END) AS Male_Count,
       CAST(AVG(CASE WHEN Gender = 'Female' THEN 1.0 * Salary END) AS INT) AS Avg_Female,
       CAST(AVG(CASE WHEN Gender = 'Male'   THEN 1.0 * Salary END) AS INT) AS Avg_Male,
       CAST(100.0 * (AVG(CASE WHEN Gender = 'Female' THEN 1.0 * Salary END) /
                     AVG(CASE WHEN Gender = 'Male'   THEN 1.0 * Salary END) - 1) AS DECIMAL(5,1)) AS Female_vs_Male_Pct
FROM dbo.vw_Employee GROUP BY JobRole ORDER BY JobRole;

-- ================================================================
-- Q13  [SIMULATED RANGE]  Salary vs the role salary range
-- ================================================================
SELECT JobRole, COUNT(*) AS Employees,
       SUM(CASE WHEN Salary < Salary_Range_Min THEN 1 ELSE 0 END) AS Below_Range,
       SUM(CASE WHEN Salary BETWEEN Salary_Range_Min AND Salary_Range_Max THEN 1 ELSE 0 END) AS Within_Range,
       SUM(CASE WHEN Salary > Salary_Range_Max THEN 1 ELSE 0 END) AS Above_Range
FROM dbo.vw_Employee GROUP BY JobRole ORDER BY JobRole;

-- ================================================================
-- Q14  [SIMULATED]  Active payroll vs department annual budget
-- ================================================================
SELECT d.Department, d.Annual_Budget, SUM(e.Salary) AS Active_Payroll,
       CAST(100.0 * SUM(e.Salary) / d.Annual_Budget AS DECIMAL(5,1)) AS Payroll_Pct_Of_Budget
FROM dbo.Dim_Department d JOIN dbo.Dim_Employee e ON e.DepartmentID = d.DepartmentID AND e.Is_Active = 1
GROUP BY d.Department, d.Annual_Budget;

-- ================================================================
-- Q15  [SIMULATED BY DESIGN]  Raise and promotion by manager rating (relationship built into the generator: a sanity check, NOT a finding)
-- ================================================================
SELECT ManagerRating, COUNT(*) AS Reviews,
       CAST(AVG(Salary_Increase_Pct) AS DECIMAL(5,2)) AS Avg_Raise_Pct,
       CAST(100.0 * SUM(CASE WHEN Promoted_After_Review = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS Promotion_Rate_Pct
FROM dbo.Fact_PerformanceReview GROUP BY ManagerRating ORDER BY ManagerRating;

-- ================================================================
-- Q16a [REAL]  Headcount by state and gender
-- ================================================================
SELECT State_Name, Office_City, Gender, COUNT(*) AS Employees
FROM dbo.vw_Employee GROUP BY State_Name, Office_City, Gender ORDER BY State_Name, Gender;

-- ================================================================
-- Q16b [REAL]  Ethnicity distribution
-- ================================================================
SELECT Ethnicity, COUNT(*) AS Employees,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,1)) AS Pct
FROM dbo.vw_Employee GROUP BY Ethnicity ORDER BY Employees DESC;

-- ================================================================
-- Q17  [PART REAL]  Review-date quality flags
-- ================================================================
SELECT Review_Date_Issue, COUNT(*) AS Reviews,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,1)) AS Pct
FROM dbo.Fact_PerformanceReview GROUP BY Review_Date_Issue;

