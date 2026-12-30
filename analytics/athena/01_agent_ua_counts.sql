-- 01_agent_ua_counts.sql
-- Classify CloudFront v2 cs_user_agent (delivery field name: cs(User-Agent)).
--
-- UA rules (regexp_like, case-insensitive). First match wins in ua_class:
--   GPTBot              = GPTBot
--   ClaudeBot           = ClaudeBot | Claude-SearchBot | Claude-User
--   PerplexityBot       = PerplexityBot | Perplexity-User
--   Grok                = Grok | xAI (word)
--   OAI-SearchBot       = OAI-SearchBot
--   Googlebot           = Googlebot | Google-Extended | GoogleOther
--   Bingbot             = bingbot | BingPreview | msnbot
--   Yeti                = Yeti (Naver)
--   other_bot           = bot|crawler|spider|slurp|Bytespider|CCBot|Diffbot|meta-externalagent
--   human_browser       = Mozilla/ (and not matched above)
--   other               = everything else
--
-- Parameters: year/month/day range in the WHERE (edit before run).
-- Unique IP counts are a rough signal only (NAT, CGNAT) — not unique people.

WITH classified AS (
  SELECT
    cs_user_agent,
    c_ip,
    CASE
      WHEN regexp_like(cs_user_agent, '(?i)GPTBot') THEN 'GPTBot'
      WHEN regexp_like(cs_user_agent, '(?i)Claude(Bot|-SearchBot|-User)') THEN 'ClaudeBot'
      WHEN regexp_like(cs_user_agent, '(?i)Perplexity(Bot|-User)') THEN 'PerplexityBot'
      WHEN regexp_like(cs_user_agent, '(?i)(Grok|xAI)') THEN 'Grok'
      WHEN regexp_like(cs_user_agent, '(?i)OAI-SearchBot') THEN 'OAI-SearchBot'
      WHEN regexp_like(cs_user_agent, '(?i)(Googlebot|Google-Extended|GoogleOther)') THEN 'Googlebot'
      WHEN regexp_like(cs_user_agent, '(?i)(bingbot|BingPreview|msnbot)') THEN 'Bingbot'
      WHEN regexp_like(cs_user_agent, '(?i)Yeti') THEN 'Yeti'
      WHEN regexp_like(cs_user_agent, '(?i)(bot|crawler|spider|slurp|Bytespider|CCBot|Diffbot|meta-externalagent)') THEN 'other_bot'
      WHEN regexp_like(cs_user_agent, '(?i)^Mozilla/') THEN 'human_browser'
      ELSE 'other'
    END AS ua_class
  FROM cloudfront_logs_v2
  WHERE year = 2026
    AND month = 12
    AND day BETWEEN 1 AND 31
)
SELECT
  ua_class,
  COUNT(*) AS requests,
  COUNT(DISTINCT c_ip) AS approx_unique_ip
FROM classified
GROUP BY ua_class
ORDER BY requests DESC;
