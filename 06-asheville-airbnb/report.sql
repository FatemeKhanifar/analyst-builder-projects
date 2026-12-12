WITH pricing AS (
    SELECT *,PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY nightly_usd) OVER(PARTITION BY neighborhood,room_type) AS p25,
             PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY nightly_usd) OVER(PARTITION BY neighborhood,room_type) AS median,
             PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY nightly_usd) OVER(PARTITION BY neighborhood,room_type) AS p75
    FROM #listing
)
SELECT neighborhood,room_type,COUNT(*) AS listings,COUNT(nightly_usd) AS listings_with_price,
       SUM(CASE WHEN availability_365=0 THEN 1 ELSE 0 END) AS zero_availability,
       CONVERT(decimal(12,2),MAX(p25)) AS price_p25,
       CONVERT(decimal(12,2),MAX(median)) AS price_p50,
       CONVERT(decimal(12,2),MAX(p75)) AS price_p75,
       AVG(1.0*availability_365) AS mean_available_days,
       SUM(recent_review_count) AS recent_reviews
INTO #neighborhood FROM pricing GROUP BY neighborhood,room_type;
WITH host_counts AS (SELECT host_id,COUNT(*) AS listings FROM #listing GROUP BY host_id),
ranked AS (SELECT *,ROW_NUMBER() OVER(ORDER BY listings DESC, host_id) AS rn FROM host_counts)
SELECT SUM(listings) AS listings,COUNT(*) AS hosts,
       SUM(CASE WHEN rn<=10 THEN listings ELSE 0 END) AS top_ten_host_listings
FROM ranked;
SELECT * FROM #neighborhood ORDER BY listings DESC,neighborhood,room_type;
