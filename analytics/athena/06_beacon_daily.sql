-- 06_beacon_daily.sql (extra) — human click events from POST /e.
-- event whitelist: prompt_copy | llms_copy | affiliate_click | agent_link_click

SELECT
  dt,
  event,
  COUNT(*) AS n,
  COUNT(DISTINCT slug) AS distinct_slugs
FROM beacon_events
WHERE dt BETWEEN '2026-12-01' AND '2026-12-31'
GROUP BY dt, event
ORDER BY dt, event;
