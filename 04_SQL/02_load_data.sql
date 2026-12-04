-- 02_load_data.sql : loads the 9 CSV files produced by 00_prepare_files.py
-- Folder: C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\New\02_load_data.sql
USE HR_Analysis;
GO

/*
    WARNING:
    The following statements remove existing data.
    Execute them only after confirming that the tables should be reloaded.
*/
TRUNCATE TABLE dbo.Fact_PerformanceReview;
TRUNCATE TABLE dbo.Dim_Employee;
TRUNCATE TABLE dbo.Dim_JobRole;
TRUNCATE TABLE dbo.Dim_Department;
TRUNCATE TABLE dbo.Dim_State;
TRUNCATE TABLE dbo.Dim_RatingLevel;
TRUNCATE TABLE dbo.Dim_SatisfactionLevel;
TRUNCATE TABLE dbo.Dim_EducationLevel;
TRUNCATE TABLE dbo.Dim_Date;
GO

/*
    BULK INSERT assumes:

    1. Each CSV file has a header row.
    2. CSV columns are in the same order as the destination table.
    3. Files use comma delimiters.
    4. Files are UTF-8 encoded.
    5. SQL Server 2017 or later is being used.
*/

BULK INSERT dbo.Dim_Date
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Dim_Date.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

BULK INSERT dbo.Dim_Department
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Dim_Department.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

BULK INSERT dbo.Dim_EducationLevel
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Dim_EducationLevel.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

BULK INSERT dbo.Dim_JobRole
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Dim_JobRole.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

BULK INSERT dbo.Dim_RatingLevel
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Dim_RatingLevel.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

BULK INSERT dbo.Dim_SatisfactionLevel
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Dim_SatisfactionLevel.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

BULK INSERT dbo.Dim_State
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Dim_State.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

BULK INSERT dbo.Dim_Employee
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Dim_Employee.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

BULK INSERT dbo.Fact_PerformanceReview
FROM 'C:\Users\DESKTOP\Desktop\Final Project Depi\Power BI\01_Data_CSVs\Fact_PerformanceReview.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

-- Validation
SELECT 'Dim_Date' AS TableName, COUNT(*) AS Cnt
FROM dbo.Dim_Date
UNION ALL
SELECT 'Dim_EducationLevel', COUNT(*)
FROM dbo.Dim_EducationLevel
UNION ALL
SELECT 'Dim_SatisfactionLevel', COUNT(*)
FROM dbo.Dim_SatisfactionLevel
UNION ALL
SELECT 'Dim_RatingLevel', COUNT(*)
FROM dbo.Dim_RatingLevel
UNION ALL
SELECT 'Dim_State', COUNT(*)
FROM dbo.Dim_State
UNION ALL
SELECT 'Dim_Department', COUNT(*)
FROM dbo.Dim_Department
UNION ALL
SELECT 'Dim_JobRole', COUNT(*)
FROM dbo.Dim_JobRole
UNION ALL
SELECT 'Dim_Employee', COUNT(*)
FROM dbo.Dim_Employee
UNION ALL
SELECT 'Fact_PerformanceReview', COUNT(*)
FROM dbo.Fact_PerformanceReview;
GO

SELECT COUNT(*) AS Leavers
FROM dbo.Dim_Employee
WHERE Attrition_Flag = 1;

SELECT COUNT(*) AS No_Manager
FROM dbo.Dim_Employee
WHERE ManagerID IS NULL;

SELECT COUNT(*) AS Leavers_With_Date
FROM dbo.Dim_Employee
WHERE TerminationDateKey IS NOT NULL;

SELECT
    EducationField,
    COUNT(*) AS Cnt
FROM dbo.Dim_Employee
GROUP BY EducationField
ORDER BY Cnt DESC;

SELECT *
FROM dbo.Dim_EducationLevel;
GO