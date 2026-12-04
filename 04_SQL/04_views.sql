-- 04_views.sql : two flat views used for the analysis questions (Power BI will use the tables themselves)
USE HR_Analysis;
GO

CREATE VIEW dbo.vw_Employee AS
SELECT e.EmployeeID, e.Full_Name, e.Gender, e.Age, e.Age_Group, e.Age_Group_Order,
       e.Ethnicity, e.MaritalStatus, ed.EducationLevel, e.EducationField,
       d.Department, j.JobRole, j.Job_Level, s.State_Name, s.Office_City,
       e.ManagerID, m.Full_Name AS Manager_Name,
       e.DistanceFromHome_KM, e.BusinessTravel,
       e.Salary, e.Salary_Band, e.Salary_Band_Order, j.Salary_Range_Min, j.Salary_Range_Max,
       e.StockOptionLevel, e.OverTime,
       e.HireDateKey AS HireDate, YEAR(e.HireDateKey) AS HireYear,
       e.Attrition, e.Attrition_Flag, e.Is_Active,
       e.TerminationDateKey AS TerminationDate, YEAR(e.TerminationDateKey) AS TerminationYear,
       e.Termination_Reason, e.Termination_Type,
       e.YearsAtCompany, e.Tenure_Band, e.Tenure_Band_Order,
       e.YearsInMostRecentRole, e.YearsSinceLastPromotion, e.YearsWithCurrManager
FROM dbo.Dim_Employee e
JOIN dbo.Dim_Department     d  ON e.DepartmentID     = d.DepartmentID
JOIN dbo.Dim_JobRole        j  ON e.JobRoleID        = j.JobRoleID
JOIN dbo.Dim_State          s  ON e.StateID          = s.StateID
JOIN dbo.Dim_EducationLevel ed ON e.EducationLevelID = ed.EducationLevelID
LEFT JOIN dbo.Dim_Employee  m  ON e.ManagerID        = m.EmployeeID;
GO

CREATE VIEW dbo.vw_Review AS
SELECT f.PerformanceID, f.EmployeeID, f.ReviewDateKey AS ReviewDate,
       YEAR(f.ReviewDateKey) AS ReviewYear, f.Review_Number, f.Review_Date_Issue,
       f.EnvironmentSatisfaction,  es.SatisfactionLevel AS Environment_Level,
       f.JobSatisfaction,          js.SatisfactionLevel AS Job_Level_Satisfaction,
       f.RelationshipSatisfaction, rs.SatisfactionLevel AS Relationship_Level,
       f.WorkLifeBalance,          wl.SatisfactionLevel AS WorkLifeBalance_Level,
       f.Avg_Satisfaction,
       f.SelfRating,    sr.RatingLevel AS Self_Rating_Level,
       f.ManagerRating, mr.RatingLevel AS Manager_Rating_Level,
       f.Rating_Gap,
       f.TrainingOpportunitiesWithinYear, f.TrainingOpportunitiesTaken, f.Training_Utilization_Pct,
       f.Salary_Increase_Pct, f.Promoted_After_Review
FROM dbo.Fact_PerformanceReview f
JOIN dbo.Dim_SatisfactionLevel es ON f.EnvironmentSatisfaction  = es.SatisfactionID
JOIN dbo.Dim_SatisfactionLevel js ON f.JobSatisfaction          = js.SatisfactionID
JOIN dbo.Dim_SatisfactionLevel rs ON f.RelationshipSatisfaction = rs.SatisfactionID
JOIN dbo.Dim_SatisfactionLevel wl ON f.WorkLifeBalance          = wl.SatisfactionID
JOIN dbo.Dim_RatingLevel       sr ON f.SelfRating               = sr.RatingID
JOIN dbo.Dim_RatingLevel       mr ON f.ManagerRating            = mr.RatingID;
GO

-- CHECK: vw_Employee = 1470 rows ; vw_Review = 6709 rows
SELECT (SELECT COUNT(*) FROM dbo.vw_Employee) AS vw_Employee_Rows, (SELECT COUNT(*) FROM dbo.vw_Review) AS vw_Review_Rows;
