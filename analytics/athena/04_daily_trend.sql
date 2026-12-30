-- 04_daily_trend.sql
-- Daily totals: all requests, bot, human, llms.txt.

SELECT
  date,
  COUNT(*) AS requests,
  SUM(CASE WHEN regexp_like(cs_user_agent, '(?i)(GPTBot|Claude(Bot|-SearchBot|-User)|Perplexity(Bot|-User)|Grok|xAI|OAI-SearchBot|Googlebot|Google-Extended|GoogleOther|bingbot|BingPreview|msnbot|Yeti|bot|crawler|spider|slurp|Bytespider|CCBot|Diffbot|meta-externalagent)') THEN 1 ELSE 0 END) AS bot_requests,
  SUM(CASE WHEN regexp_like(cs_user_agent, '(?i)^Mozilla/')
            AND NOT regexp_like(cs_user_agent, '(?i)(bot|crawler|spider|slurp|GPTBot|Claude|Perplexity|Grok|xAI|OAI-SearchBot|Googlebot|bingbot|Yeti)') THEN 1 ELSE 0 END) AS human_requests,
  SUM(CASE WHEN cs_uri_stem = '/llms.txt' THEN 1 ELSE 0 END) AS llms_txt_requests
FROM cloudfront_logs_v2
WHERE year = 2026
  AND month = 12
  AND day BETWEEN 1 AND 31
GROUP BY date
ORDER BY date;
