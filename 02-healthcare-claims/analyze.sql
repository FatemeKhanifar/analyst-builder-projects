SET NOCOUNT ON;
CREATE TABLE #claims (
    claim_id int PRIMARY KEY,
    member_id int NOT NULL,
    service_date date NOT NULL,
    service_type varchar(20) NOT NULL,
    diagnosis_group varchar(16) NOT NULL,
    procedure_group varchar(16) NOT NULL,
    billed decimal(12,2) NOT NULL CHECK(billed>=0),
    paid decimal(12,2) NOT NULL,
    CHECK(paid BETWEEN 0 AND billed)
);
WITH n AS (
    SELECT TOP (2400) ROW_NUMBER() OVER(ORDER BY a.object_id,b.object_id) AS i
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
), sample AS (
    SELECT i,CHOOSE(1+i%4,'Inpatient','Outpatient','Emergency','Pharmacy') AS service_type,
           CASE i%4 WHEN 0 THEN 1500 WHEN 1 THEN 190 WHEN 2 THEN 480 ELSE 65 END + (i*37)%880 AS billed
    FROM n
)
INSERT #claims
SELECT i,1+(i*43)%520,DATEADD(day,i%365,CONVERT(date,'20250101')),
       service_type,CONCAT('DX-',i%9),CONCAT('PX-',i%15),billed,
       CONVERT(decimal(12,2),billed*(0.5+(i%40)/100.0))
FROM sample;
WITH ranked AS (
 SELECT *,PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY paid) OVER(PARTITION BY service_type) AS median_paid,
     ROW_NUMBER() OVER (ORDER BY paid DESC,claim_id) AS high_cost_rank
 FROM #claims
)
SELECT service_type,COUNT(*) AS claims,COUNT(DISTINCT member_id) AS members,
       SUM(billed) AS billed,SUM(paid) AS paid,
       CONVERT(decimal(12,6),SUM(paid)/NULLIF(SUM(billed),0)) AS paid_to_billed,
       CONVERT(decimal(12,2),AVG(paid)) AS avg_paid,CONVERT(decimal(12,2),MAX(median_paid)) AS median_paid,
       SUM(CASE WHEN high_cost_rank<=120 THEN paid ELSE 0 END) AS top_five_pct_paid
INTO #summary FROM ranked GROUP BY service_type;
IF EXISTS(SELECT SUM(billed),SUM(paid),COUNT(*) FROM #claims EXCEPT SELECT SUM(billed),SUM(paid),SUM(claims) FROM #summary)
    THROW 52200,'Service aggregates failed to reconcile.',1;
SELECT COUNT(*) AS claims,COUNT(DISTINCT member_id) AS members,SUM(billed) AS billed,SUM(paid) AS paid FROM #claims;
SELECT * FROM #summary ORDER BY paid DESC;
SELECT diagnosis_group,procedure_group,COUNT(*) AS claims,SUM(paid) AS paid
FROM #claims GROUP BY diagnosis_group,procedure_group HAVING COUNT(*)>=10 ORDER BY paid DESC;
