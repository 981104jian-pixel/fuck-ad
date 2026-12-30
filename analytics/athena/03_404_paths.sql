-- 03_404_paths.sql
-- sc_status = 404 path TOP N. Includes missing slugs and /reviews.json
-- (smoke test: /reviews.json must 404 — that row appearing here is expected).

SELECT
  cs_uri_stem,
  COUNT(*) AS n_404,
  COUNT(DISTINCT c_ip) AS approx_unique_ip
FROM cloudfront_logs_v2
WHERE year = 2026
  AND month = 12
  AND day BETWEEN 1 AND 31
  AND sc_status = '404'
GROUP BY cs_uri_stem
ORDER BY n_404 DESC
LIMIT 50;
