-- 01_create_tables.sql : creates the 9 tables (primary keys only; foreign keys are added in step 03)
-- Run the whole file once. Re-running is safe (it drops and recreates the tables).

USE HR_Analysis;
GO

-- Reset : drop views, then fact, then dimensions
DROP VIEW  IF EXISTS dbo.vw_Review;
DROP VIEW  IF EXISTS dbo.vw_Employee;
DROP TABLE IF EXISTS dbo.Fact_PerformanceReview;
DROP TABLE IF EXISTS dbo.Dim_Employee;
DROP TABLE IF EXISTS dbo.Dim_Department;
DROP TABLE IF EXISTS dbo.Dim_JobRole;
DROP TABLE IF EXISTS dbo.Dim_State;
DROP TABLE IF EXISTS dbo.Dim_EducationLevel;
DROP TABLE IF EXISTS dbo.Dim_SatisfactionLevel;
DROP TABLE IF EXISTS dbo.Dim_RatingLevel;
DROP TABLE IF EXISTS dbo.Dim_Date;
GO

CREATE TABLE dbo.Dim_Date (
    DateKey     DATE         NOT NULL CONSTRAINT PK_Dim_Date PRIMARY KEY,
    [Date]      DATE         NOT NULL,
    [Month]     TINYINT      NOT NULL,
    Month_Name  NVARCHAR(20) NOT NULL,
    [Quarter]   TINYINT      NOT NULL,
    [Year]      SMALLINT     NOT NULL
);

CREATE TABLE dbo.Dim_EducationLevel (
    EducationLevelID INT           NOT NULL CONSTRAINT PK_Dim_EducationLevel PRIMARY KEY,
    EducationLevel   NVARCHAR(50)  NOT NULL
);

CREATE TABLE dbo.Dim_SatisfactionLevel (
    SatisfactionID    INT          NOT NULL CONSTRAINT PK_Dim_SatisfactionLevel PRIMARY KEY,
    SatisfactionLevel NVARCHAR(50) NOT NULL
);

CREATE TABLE dbo.Dim_RatingLevel (
    RatingID    INT          NOT NULL CONSTRAINT PK_Dim_RatingLevel PRIMARY KEY,
    RatingLevel NVARCHAR(50) NOT NULL
);

CREATE TABLE dbo.Dim_State (
    StateID     INT          NOT NULL CONSTRAINT PK_Dim_State PRIMARY KEY,
    State_Code  NVARCHAR(5)  NOT NULL,
    State_Name  NVARCHAR(50) NOT NULL,
    Office_City NVARCHAR(50) NOT NULL
);

CREATE TABLE dbo.Dim_Department (
    DepartmentID    INT           NOT NULL CONSTRAINT PK_Dim_Department PRIMARY KEY,
    Department      NVARCHAR(50)  NOT NULL,
    Department_Head NVARCHAR(20)  NULL,
    Annual_Budget   DECIMAL(15,2) NULL
);

CREATE TABLE dbo.Dim_JobRole (
    JobRoleID        INT          NOT NULL CONSTRAINT PK_Dim_JobRole PRIMARY KEY,
    JobRole          NVARCHAR(50) NOT NULL,
    Job_Level        NVARCHAR(20) NOT NULL,
    Salary_Range_Min INT          NOT NULL,
    Salary_Range_Max INT          NOT NULL
);

CREATE TABLE dbo.Dim_Employee (
    EmployeeID              NVARCHAR(20)  NOT NULL CONSTRAINT PK_Dim_Employee PRIMARY KEY,
    FirstName               NVARCHAR(50)  NOT NULL,
    LastName                NVARCHAR(50)  NOT NULL,
    Full_Name               NVARCHAR(100) NOT NULL,
    Gender                  NVARCHAR(30)  NOT NULL,
    Age                     INT           NOT NULL,
    Age_Group               NVARCHAR(10)  NOT NULL,
    Ethnicity               NVARCHAR(50)  NOT NULL,
    MaritalStatus           NVARCHAR(20)  NOT NULL,
    EducationLevelID        INT           NOT NULL,
    EducationField          NVARCHAR(50)  NOT NULL,
    DepartmentID            INT           NOT NULL,
    JobRoleID               INT           NOT NULL,
    StateID                 INT           NOT NULL,
    ManagerID               NVARCHAR(20)  NULL,
    DistanceFromHome_KM     INT           NOT NULL,
    BusinessTravel          NVARCHAR(30)  NOT NULL,
    Salary                  INT           NOT NULL,
    Salary_Band             NVARCHAR(15)  NOT NULL,
    StockOptionLevel        INT           NOT NULL,
    OverTime                NVARCHAR(3)   NOT NULL,
    HireDateKey             DATE          NOT NULL,
    Attrition               NVARCHAR(3)   NOT NULL,
    TerminationDateKey      DATE          NULL,
    Termination_Reason      NVARCHAR(30)  NULL,
    YearsAtCompany          INT           NOT NULL,
    Tenure_Band             NVARCHAR(10)  NOT NULL,
    YearsInMostRecentRole   INT           NOT NULL,
    YearsSinceLastPromotion INT           NOT NULL,
    YearsWithCurrManager    INT           NOT NULL,
    Attrition_Flag          TINYINT       NOT NULL,
    Is_Active               TINYINT       NOT NULL,
    Termination_Type        NVARCHAR(20)  NULL,
    Age_Group_Order         TINYINT       NOT NULL,
    Salary_Band_Order       TINYINT       NOT NULL,
    Tenure_Band_Order       TINYINT       NOT NULL
);

CREATE TABLE dbo.Fact_PerformanceReview (
    PerformanceID                   NVARCHAR(20)  NOT NULL CONSTRAINT PK_Fact_PerformanceReview PRIMARY KEY,
    EmployeeID                      NVARCHAR(20)  NOT NULL,
    ReviewDateKey                   DATE          NOT NULL,
    EnvironmentSatisfaction         INT           NOT NULL,
    JobSatisfaction                 INT           NOT NULL,
    RelationshipSatisfaction        INT           NOT NULL,
    WorkLifeBalance                 INT           NOT NULL,
    SelfRating                      INT           NOT NULL,
    ManagerRating                   INT           NOT NULL,
    TrainingOpportunitiesWithinYear INT           NOT NULL,
    TrainingOpportunitiesTaken      INT           NOT NULL,
    Training_Utilization_Pct        DECIMAL(8,2)  NULL,
    Rating_Gap                      INT           NOT NULL,
    Avg_Satisfaction                DECIMAL(4,2)  NOT NULL,
    Review_Number                   INT           NOT NULL,
    Salary_Increase_Pct             DECIMAL(5,2)  NULL,
    Promoted_After_Review           NVARCHAR(3)   NULL,
    Review_Date_Issue               NVARCHAR(20)  NOT NULL
);
GO

-- CHECK: expect 9 tables ; Dim_Employee = 36 columns ; Fact_PerformanceReview = 18 columns
SELECT TABLE_NAME, COUNT(*) AS Columns_Count
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo' AND (TABLE_NAME LIKE 'Dim[_]%' OR TABLE_NAME = 'Fact_PerformanceReview')
GROUP BY TABLE_NAME ORDER BY TABLE_NAME;
