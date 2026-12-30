-- 05_human_vs_bot.sql
-- Overall and daily human vs bot share, plus bot-class share.

WITH classified AS (
  SELECT
    date,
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
  date,
  COUNT(*) AS requests,
  ROUND(1.0 * SUM(CASE WHEN ua_class = 'human_browser' THEN 1 ELSE 0 END) / COUNT(*), 3) AS human_share,
  ROUND(1.0 * SUM(CASE WHEN ua_class NOT IN ('human_browser', 'other') THEN 1 ELSE 0 END) / COUNT(*), 3) AS bot_share,
  SUM(CASE WHEN ua_class = 'GPTBot' THEN 1 ELSE 0 END) AS gptbot,
  SUM(CASE WHEN ua_class = 'ClaudeBot' THEN 1 ELSE 0 END) AS claudebot,
  SUM(CASE WHEN ua_class = 'PerplexityBot' THEN 1 ELSE 0 END) AS perplexitybot,
  SUM(CASE WHEN ua_class = 'Grok' THEN 1 ELSE 0 END) AS grok,
  SUM(CASE WHEN ua_class = 'OAI-SearchBot' THEN 1 ELSE 0 END) AS oai_searchbot,
  SUM(CASE WHEN ua_class = 'Googlebot' THEN 1 ELSE 0 END) AS googlebot,
  SUM(CASE WHEN ua_class = 'Bingbot' THEN 1 ELSE 0 END) AS bingbot,
  SUM(CASE WHEN ua_class = 'Yeti' THEN 1 ELSE 0 END) AS yeti,
  SUM(CASE WHEN ua_class = 'other_bot' THEN 1 ELSE 0 END) AS other_bot
FROM classified
GROUP BY date
ORDER BY date;
