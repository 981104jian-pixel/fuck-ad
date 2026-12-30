-- 02_top_slugs.sql
-- Top N paths: llms.txt and /p/{slug}.html
-- Unique IP is a reference count only (NAT). Bot vs human uses the same UA table as 01.

WITH hits AS (
  SELECT
    cs_uri_stem,
    c_ip,
    cs_user_agent,
    CASE
      WHEN regexp_like(cs_user_agent, '(?i)(GPTBot|Claude(Bot|-SearchBot|-User)|Perplexity(Bot|-User)|Grok|xAI|OAI-SearchBot|Googlebot|Google-Extended|GoogleOther|bingbot|BingPreview|msnbot|Yeti|bot|crawler|spider|slurp|Bytespider|CCBot|Diffbot|meta-externalagent)') THEN 'bot'
      WHEN regexp_like(cs_user_agent, '(?i)^Mozilla/') THEN 'human'
      ELSE 'other'
    END AS actor,
    regexp_extract(cs_uri_stem, '^/p/([a-z0-9-]+)\\.html$', 1) AS slug
  FROM cloudfront_logs_v2
  WHERE year = 2026
    AND month = 12
    AND day BETWEEN 1 AND 31
    AND (
      cs_uri_stem = '/llms.txt'
      OR regexp_like(cs_uri_stem, '^/p/[a-z0-9-]+\\.html$')
    )
)
SELECT
  COALESCE(slug, 'llms.txt') AS slug_or_file,
  cs_uri_stem,
  COUNT(*) AS requests,
  COUNT(DISTINCT c_ip) AS approx_unique_ip,
  ROUND(1.0 * SUM(CASE WHEN actor = 'bot' THEN 1 ELSE 0 END) / COUNT(*), 3) AS bot_ratio,
  ROUND(1.0 * SUM(CASE WHEN actor = 'human' THEN 1 ELSE 0 END) / COUNT(*), 3) AS human_ratio
FROM hits
GROUP BY COALESCE(slug, 'llms.txt'), cs_uri_stem
ORDER BY requests DESC
LIMIT 50;
