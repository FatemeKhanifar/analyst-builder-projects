SET NOCOUNT ON;
DECLARE @AsOf date='20260101';
CREATE TABLE #loan (
    loan_id int PRIMARY KEY,
    originated date NOT NULL,
    principal decimal(12,2) NOT NULL CHECK(principal>0),
    term_months smallint NOT NULL CHECK(term_months IN (24,36,60)),
    interest_bps smallint NOT NULL CHECK(interest_bps>0),
    default_date date NULL,
    CHECK (default_date>=originated OR default_date IS NULL)
);
WITH n AS (
    SELECT TOP (1800) ROW_NUMBER() OVER(ORDER BY a.object_id,b.object_id) AS i
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
), fixture AS (
    SELECT i,DATEADD(day,i%1100,CONVERT(date,'20230101')) AS originated,
           1500+(i*137)%19500 AS principal,CHOOSE(1+i%3,24,36,60) AS term_months,
           650+(i*139)%1700 AS interest_bps FROM n
)
INSERT #loan
SELECT i,originated,principal,term_months,interest_bps,
       CASE WHEN (i*127)%100 < 4+interest_bps/160
            THEN DATEADD(day,40+(i*37)%430,originated) END
FROM fixture;
SELECT *,DATEFROMPARTS(YEAR(originated),1,1) AS cohort,
       CASE WHEN interest_bps<1000 THEN 'Below 10%'
            WHEN interest_bps<1800 THEN '10% to below 18%' ELSE '18% or above' END AS rate_band,
       CASE WHEN DATEADD(month,12,originated)<=@AsOf
            THEN CONVERT(int,CASE WHEN default_date<DATEADD(month,12,originated) THEN 1 ELSE 0 END) END AS default_12m
INTO #labeled FROM #loan;
IF (SELECT COUNT(*) FROM #labeled)<>1800 OR NOT EXISTS(SELECT 1 FROM #labeled WHERE default_12m IS NULL)
    THROW 52100,'Fixture coverage or maturity check failed.',1;
IF EXISTS(SELECT 1 FROM #labeled WHERE default_12m=1 AND default_date>@AsOf)
    THROW 52101,'Outcome leakage beyond the observation cutoff.',1;
SELECT COUNT(*) AS all_loans,COUNT(default_12m) AS mature_loans,COUNT(*)-COUNT(default_12m) AS immature_loans,
       SUM(default_12m) AS defaulted_mature_loans,
       CONVERT(decimal(9,4),1.0*SUM(default_12m)/NULLIF(COUNT(default_12m),0)) AS default_rate_12m
FROM #labeled;
SELECT cohort,term_months,rate_band,COUNT(*) AS loans,COUNT(default_12m) AS mature_loans,
       SUM(default_12m) AS defaults,
       CONVERT(decimal(9,4),1.0*SUM(default_12m)/NULLIF(COUNT(default_12m),0)) AS default_rate_12m
FROM #labeled GROUP BY cohort,term_months,rate_band ORDER BY cohort,term_months,rate_band;
