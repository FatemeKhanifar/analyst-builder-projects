WITH national_values AS (
    SELECT yr,SUM(registrations) AS all_fuels,
           SUM(CASE WHEN fuel='EV' THEN registrations ELSE 0 END) AS electric,
           SUM(CASE WHEN fuel='PHEV' THEN registrations ELSE 0 END) AS plug_in_hybrid,
           SUM(CASE WHEN fuel='HEV' THEN registrations ELSE 0 END) AS hybrid
    FROM #registration GROUP BY yr
)
SELECT *,CONVERT(decimal(12,6),1.0*electric/NULLIF(all_fuels,0)) AS ev_share FROM national_values ORDER BY yr;
WITH state_totals AS (
    SELECT yr,jurisdiction,SUM(registrations) AS all_fuels,
           SUM(CASE WHEN fuel='EV' THEN registrations ELSE 0 END) AS electric
    FROM #registration GROUP BY yr,jurisdiction
), history AS (
    SELECT *,LAG(yr) OVER(PARTITION BY jurisdiction ORDER BY yr) AS prior_year,
           LAG(electric) OVER(PARTITION BY jurisdiction ORDER BY yr) AS prior_electric
    FROM state_totals
)
SELECT yr,jurisdiction,all_fuels,electric,
    CONVERT(decimal(12,6),1.0*electric/NULLIF(all_fuels,0)) AS ev_share,
    CASE WHEN prior_year=yr-1 THEN electric-prior_electric END AS ev_delta,
    CASE WHEN prior_year=yr-1 THEN CONVERT(decimal(12,6),1.0*(electric-prior_electric)/NULLIF(prior_electric,0)) END AS ev_growth
FROM history ORDER BY yr,jurisdiction;
