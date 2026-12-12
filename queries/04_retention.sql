-- 04: Weekly cohort retention — % of each week's new users active in later weeks
-- Pattern: (1) first-seen week per user, (2) every active week, (3) join + weeks since first, (4) / cohort size
WITH events AS (
  SELECT user_pseudo_id, PARSE_DATE('%Y%m%d', event_date) AS dt
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
first_seen AS (
  SELECT user_pseudo_id, DATE_TRUNC(MIN(dt), WEEK) AS cohort_week
  FROM events GROUP BY user_pseudo_id
),
activity AS (
  SELECT DISTINCT user_pseudo_id, DATE_TRUNC(dt, WEEK) AS active_week
  FROM events
),
cohort_size AS (
  SELECT cohort_week, COUNT(*) AS n FROM first_seen GROUP BY cohort_week
)
SELECT
  f.cohort_week,
  DATE_DIFF(a.active_week, f.cohort_week, WEEK) AS week_n,
  c.n AS cohort_users,
  COUNT(*) AS active_users,
  ROUND(100 * COUNT(*) / c.n, 1) AS retention_pct
FROM first_seen f
JOIN activity a    USING (user_pseudo_id)
JOIN cohort_size c USING (cohort_week)
WHERE DATE_DIFF(a.active_week, f.cohort_week, WEEK) BETWEEN 0 AND 8
GROUP BY f.cohort_week, week_n, c.n
ORDER BY f.cohort_week, week_n;
