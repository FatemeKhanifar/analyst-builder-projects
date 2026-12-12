SET NOCOUNT ON;
CREATE TABLE #patient (
    patient_id int PRIMARY KEY,
    age_band varchar(10) NOT NULL,
    insurance varchar(20) NOT NULL,
    postal_group varchar(10) NULL
);
CREATE TABLE #visit (
    visit_id int PRIMARY KEY,
    patient_id int NOT NULL,
    visit_date date NOT NULL,
    diagnosis_group varchar(12) NULL,
    procedure_group varchar(12) NULL
);
WITH n AS (
    SELECT TOP (500) ROW_NUMBER() OVER(ORDER BY object_id) AS i FROM sys.all_objects
)
INSERT #patient
SELECT i,CHOOSE(1+i%4,'0-17','18-39','40-64','65+'),
       CHOOSE(1+(i/7+i%3)%4,'Commercial','Public','Self Pay','Unknown'),
       CASE WHEN i%11<>0 THEN CONCAT('Zone ',1+i%6) END
FROM n;
WITH n AS (
    SELECT TOP (2000) ROW_NUMBER() OVER(ORDER BY a.object_id,b.object_id) AS i
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT #visit
SELECT i,1+(i*37)%500,DATEADD(day,i%365,CONVERT(date,'20250101')),
       CASE WHEN i%17<>0 THEN CONCAT('DX-',i%11) END,
       CASE WHEN i%23<>0 THEN CONCAT('PX-',i%7) END FROM n;
IF EXISTS (SELECT 1 FROM #visit v LEFT JOIN #patient p ON v.patient_id=p.patient_id WHERE p.patient_id IS NULL)
    THROW 52300,'Orphaned visits.',1;
SELECT COUNT(*) AS visits,COUNT(DISTINCT patient_id) AS patients,
       COUNT(*)-COUNT(diagnosis_group) AS missing_diagnosis,
       COUNT(*)-COUNT(procedure_group) AS missing_procedure FROM #visit;
SELECT age_band,insurance,COUNT(*) AS patients,COUNT(*)-COUNT(postal_group) AS missing_postal_group
FROM #patient GROUP BY age_band,insurance HAVING COUNT(*)>=10 ORDER BY age_band,insurance;
SELECT DATEFROMPARTS(YEAR(visit_date),MONTH(visit_date),1) AS month_start,diagnosis_group,
       COUNT(*) AS visits,COUNT(DISTINCT patient_id) AS patients
FROM #visit WHERE diagnosis_group IS NOT NULL
GROUP BY DATEFROMPARTS(YEAR(visit_date),MONTH(visit_date),1),diagnosis_group
HAVING COUNT(*)>=10 ORDER BY month_start,visits DESC;
