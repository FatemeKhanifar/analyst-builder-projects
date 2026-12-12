SELECT COUNT(*) AS inspection_events, COUNT(DISTINCT camis) AS establishments,
       COUNT(CASE WHEN grade='A' THEN 1 END) AS grade_a, COUNT(CASE WHEN grade='B' THEN 1 END) AS grade_b,
       COUNT(CASE WHEN grade='C' THEN 1 END) AS grade_c, COUNT(*)-COUNT(grade) AS without_abc_grade,
       COUNT(CASE WHEN inspection_type LIKE '%Initial Inspection%' THEN 1 END) AS initial_events,
       COUNT(CASE WHEN inspection_type LIKE '%Re-inspection%' THEN 1 END) AS reinspections
FROM #inspection;
SELECT borough,cuisine,COUNT(*) AS inspection_events,COUNT(grade) AS graded_events,
       COUNT(CASE WHEN grade='A' THEN 1 END) AS grade_a
FROM #inspection GROUP BY borough,cuisine ORDER BY inspection_events DESC,borough,cuisine;
SELECT code,COUNT(*) AS recorded_events,SUM(CONVERT(int,is_critical)) AS critical_events
FROM #violation GROUP BY code ORDER BY recorded_events DESC,code;
WITH counts AS (SELECT camis,COUNT(*) AS inspections FROM #inspection GROUP BY camis)
SELECT inspections,COUNT(*) AS establishments FROM counts GROUP BY inspections ORDER BY inspections;
