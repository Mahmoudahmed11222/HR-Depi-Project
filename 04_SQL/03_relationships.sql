-- 03_relationships.sql : adds the 15 foreign keys (run only AFTER step 02 numbers match)
USE HR_Analysis;
GO

ALTER TABLE dbo.Dim_Employee ADD CONSTRAINT FK_Emp_Edu
    FOREIGN KEY (EducationLevelID) REFERENCES dbo.Dim_EducationLevel(EducationLevelID);
ALTER TABLE dbo.Dim_Employee ADD CONSTRAINT FK_Emp_Dept
    FOREIGN KEY (DepartmentID) REFERENCES dbo.Dim_Department(DepartmentID);
ALTER TABLE dbo.Dim_Employee ADD CONSTRAINT FK_Emp_Job
    FOREIGN KEY (JobRoleID) REFERENCES dbo.Dim_JobRole(JobRoleID);
ALTER TABLE dbo.Dim_Employee ADD CONSTRAINT FK_Emp_State
    FOREIGN KEY (StateID) REFERENCES dbo.Dim_State(StateID);
ALTER TABLE dbo.Dim_Employee ADD CONSTRAINT FK_Emp_Manager
    FOREIGN KEY (ManagerID) REFERENCES dbo.Dim_Employee(EmployeeID);
ALTER TABLE dbo.Dim_Employee ADD CONSTRAINT FK_Emp_HireDate
    FOREIGN KEY (HireDateKey) REFERENCES dbo.Dim_Date(DateKey);
ALTER TABLE dbo.Dim_Employee ADD CONSTRAINT FK_Emp_TermDate
    FOREIGN KEY (TerminationDateKey) REFERENCES dbo.Dim_Date(DateKey);
ALTER TABLE dbo.Fact_PerformanceReview ADD CONSTRAINT FK_Perf_Emp
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Dim_Employee(EmployeeID);
ALTER TABLE dbo.Fact_PerformanceReview ADD CONSTRAINT FK_Perf_ReviewDate
    FOREIGN KEY (ReviewDateKey) REFERENCES dbo.Dim_Date(DateKey);
ALTER TABLE dbo.Fact_PerformanceReview ADD CONSTRAINT FK_Perf_EnvSat
    FOREIGN KEY (EnvironmentSatisfaction) REFERENCES dbo.Dim_SatisfactionLevel(SatisfactionID);
ALTER TABLE dbo.Fact_PerformanceReview ADD CONSTRAINT FK_Perf_JobSat
    FOREIGN KEY (JobSatisfaction) REFERENCES dbo.Dim_SatisfactionLevel(SatisfactionID);
ALTER TABLE dbo.Fact_PerformanceReview ADD CONSTRAINT FK_Perf_RelSat
    FOREIGN KEY (RelationshipSatisfaction) REFERENCES dbo.Dim_SatisfactionLevel(SatisfactionID);
ALTER TABLE dbo.Fact_PerformanceReview ADD CONSTRAINT FK_Perf_WLB
    FOREIGN KEY (WorkLifeBalance) REFERENCES dbo.Dim_SatisfactionLevel(SatisfactionID);
ALTER TABLE dbo.Fact_PerformanceReview ADD CONSTRAINT FK_Perf_SelfRating
    FOREIGN KEY (SelfRating) REFERENCES dbo.Dim_RatingLevel(RatingID);
ALTER TABLE dbo.Fact_PerformanceReview ADD CONSTRAINT FK_Perf_MgrRating
    FOREIGN KEY (ManagerRating) REFERENCES dbo.Dim_RatingLevel(RatingID);
GO

-- CHECK: expect 15 foreign keys
SELECT COUNT(*) AS Foreign_Keys FROM sys.foreign_keys;
SELECT OBJECT_NAME(parent_object_id) AS Child_Table, name AS FK_Name, OBJECT_NAME(referenced_object_id) AS Parent_Table
FROM sys.foreign_keys ORDER BY Child_Table, FK_Name;
