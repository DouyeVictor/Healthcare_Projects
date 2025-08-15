/*steps
Created Database
Imported Tables from NHS site
*/
--dataset Source: https://www.england.nhs.uk/statistics/statistical-work-areas/ae-waiting-times-and-activity/
Use Healthcare
-- Add a column for month/year (as a string)
ALTER TABLE May_2024 ADD month_year VARCHAR(7);

-- Update all rows with '05/2024' for May 2024
UPDATE May_2024 SET month_year = '05/2024';
Select*
From May_2024
UPDATE May_2024 SET month_year = '05/2024'

ALTER TABLE June_2024 ADD month_year VARCHAR(7);
UPDATE June_2024 SET month_year = '06/2024'

ALTER TABLE July_2024 ADD month_year VARCHAR(7);


UPDATE July_2024 SET month_year = '07/2024'

ALTER TABLE August_2024 ADD month_year VARCHAR(7);
UPDATE August_2024 SET month_year = '08/2024'

ALTER TABLE September_2024 ADD month_year VARCHAR(7);
UPDATE September_2024 SET month_year = '09/2024'

ALTER TABLE October_2024 ADD month_year VARCHAR(7);
UPDATE October_2024 SET month_year = '10/2024'

ALTER TABLE November_2024 ADD month_year VARCHAR(7)
UPDATE November_2024 SET month_year = '11/2024'

ALTER TABLE December_2024 ADD month_year VARCHAR(7)
UPDATE December_2024 SET month_year = '12/2024'

ALTER TABLE January_2025 ADD month_year VARCHAR(7)
UPDATE January_2025 SET month_year = '01/2025'

ALTER TABLE February_2025 ADD month_year VARCHAR(7)
UPDATE February_2025 SET month_year = '02/2025'

ALTER TABLE March_2025 ADD month_year VARCHAR(7)
UPDATE March_2025 SET month_year = '03/2025'

ALTER TABLE April_2025 ADD month_year VARCHAR(7)
UPDATE April_2025 SET month_year = '04/2025'

--Combining Tables
--CREATE TABLE combined_Data AS
SELECT * FROM May_2024
UNION ALL
SELECT * FROM June_2024
UNION ALL
SELECT * FROM July_2024
UNION ALL
SELECT * FROM August_2024
UNION ALL
SELECT * FROM September_2024
UNION ALL
SELECT * FROM October_2024
UNION ALL
SELECT * FROM November_2024
UNION ALL
SELECT * FROM December_2024
UNION ALL
SELECT * FROM January_2025
UNION ALL
SELECT * FROM February_2025
UNION ALL
SELECT * FROM March_2025
UNION ALL
SELECT * FROM April_2025

/*Create Table Combined_NHS 
(
[Period] NVARCHAR(200), Org_Code NVARCHAR(200), Parent_Org NVARCHAR(200), Org_name NVARCHAR(200), A_E_attendances_Type_1 INT,
A_E_attendances_Type_2 INT, A_E_attendances_Type_OtherA_E_Department INT, A_E_attendances_Booked_Appointments_Type_1 INT, A_E_attendances_Booked_Appointments_Type_2 INT,Attendees_over_4hrs_Type_1 INT, 
Attendees_over_4hrs_Type_2 INT, Attendees_over_4hrs_Booked_Other_Department INT, Patients_who_have_waited_4_12_hs_from_DTA_to_admission INT,
Patients_who_have_waited_12_hs_from_DTA_to_admission INT, Emergency_admissions_via_A_E_Type_2 INT, Emergency_admissions_via_A_E_Other_A_E_department INT,
Other_emergency_admissions INT, month_year Nvarchar(200)
)*/
Alter Table September_2024
Drop Column column23, column24, column25, column26, column27, a
--Going back to run union all the tables

Select*
Into Combined_NHS_Data
From (
SELECT * FROM May_2024
UNION ALL
SELECT * FROM June_2024
UNION ALL
SELECT * FROM July_2024
UNION ALL
SELECT * FROM August_2024
UNION ALL
SELECT * FROM September_2024
UNION ALL
SELECT * FROM October_2024
UNION ALL
SELECT * FROM November_2024
UNION ALL
SELECT * FROM December_2024
UNION ALL
SELECT * FROM January_2025
UNION ALL
SELECT * FROM February_2025
UNION ALL
SELECT * FROM March_2025
UNION ALL
SELECT * FROM April_2025)
AS All_Months
--Checking new column
Select *
From Combined_NHS_Data
Delete From Combined_NHS_Data
Where [Period] = 'Total'

--Analysis
Create View vw_Total_Attendances_By_Org AS
Select Org_name, SUM(A_E_attendances_Type_1 + A_E_attendances_Type_2 + A_E_attendances_Other_A_E_Department) AS Total_Attendances
From Combined_NHS_Data
Group by Org_name
Order by Total_Attendances Desc
Select*
from vw_Total_Attendances_By_Org
order by Total_Attendances desc

--Monthly Attendance
Create View Monthly_Attendance AS
SELECT month_year AS [Month], 
       SUM(A_E_attendances_Type_1 + A_E_attendances_Type_2 + A_E_attendances_Other_A_E_Department) AS Monthly_Attendance
FROM Combined_NHS_Data
GROUP BY month_year
ORDER BY month_year Desc

Create View Percentage_of_Emergency_Admissions AS
SELECT Org_name,
       SUM(Emergency_admissions_via_A_E_Type_1 + Emergency_admissions_via_A_E_Type_2 + Emergency_admissions_via_A_E_Other_A_E_department) * 1.0 /
       NULLIF(SUM(A_E_attendances_Type_1 + A_E_attendances_Type_2 + A_E_attendances_Other_A_E_Department), 0) AS Admission_Rate
FROM Combined_NHS_Data
GROUP BY Org_name
ORDER BY Admission_Rate DESC;

Create View Over4hrWaits AS
SELECT Org_name,
       SUM(Attendances_over_4hrs_Booked_Appointments_Type_1 + Attendances_over_4hrs_Booked_Appointments_Type_2 + Attendances_over_4hrs_Booked_Appointments_Other_Department) AS Over4hrWaits
FROM Combined_NHS_Data
GROUP BY Org_name
ORDER BY Over4hrWaits DESC;

Create View LongWaits AS
SELECT Org_name, SUM(Patients_who_have_waited_12_hrs_from_DTA_to_admission) AS LongWaits
FROM Combined_NHS_Data
GROUP BY Org_name
ORDER BY LongWaits DESC;

Create View Booked_Unbooked AS
SELECT Org_name,
       SUM(A_E_attendances_Booked_Appointments_Type_1 + A_E_attendances_Booked_Appointments_Type_2 + A_E_attendances_Booked_Appointments_Other_Department) AS Booked,
       SUM(A_E_attendances_Type_1 + A_E_attendances_Type_2 + A_E_attendances_Other_A_E_Department) -
       SUM(A_E_attendances_Booked_Appointments_Type_1 + A_E_attendances_Booked_Appointments_Type_2 + A_E_attendances_Booked_Appointments_Other_Department) AS Unbooked
FROM Combined_NHS_Data
GROUP BY Org_name
Order by Org_name

Create View Emergency_by_Type AS
SELECT Org_name,
       SUM(Emergency_admissions_via_A_E_Type_1) AS Type1,
       SUM(Emergency_admissions_via_A_E_Type_2) AS Type2,
       SUM(Emergency_admissions_via_A_E_Other_A_E_department) AS Other
FROM Combined_NHS_Data
GROUP BY Org_name;

Create View month_greaterthan_12hrs AS
SELECT Month_year,
       SUM(Patients_who_have_waited_12_hrs_from_DTA_to_admission) AS LongWaits
FROM Combined_NHS_Data
GROUP BY month_year
Order by month_year

Create View zero_admissions AS
SELECT Org_name
FROM Combined_NHS_Data
WHERE A_E_attendances_Type_1 = 0 AND A_E_attendances_Type_2 = 0 AND A_E_attendances_Other_A_E_Department = 0;

Select @@SERVERNAME AS 'Server Name'