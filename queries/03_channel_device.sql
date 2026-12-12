-- 03: Conversion and revenue by first-touch traffic channel x device
-- Technique: roll events up to one row per user in a CTE, then segment
WITH users AS (
  SELECT
    user_pseudo_id,
    ANY_VALUE(traffic_source.medium) AS medium,   -- GA4 traffic_source = user's first-touch channel
    ANY_VALUE(device.category)       AS device,
    MAX(IF(event_name = 'purchase', 1, 0))            AS purchased,
    SUM(IFNULL(ecommerce.purchase_revenue_in_usd, 0)) AS revenue
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  GROUP BY user_pseudo_id
)
SELECT
  medium,
  device,
  COUNT(*)                          AS users,
  SUM(purchased)                    AS buyers,
  ROUND(100 * AVG(purchased), 2)    AS conversion_pct,
  ROUND(SUM(revenue), 0)            AS revenue_usd,
  ROUND(SUM(revenue) / COUNT(*), 2) AS revenue_per_user
FROM users
GROUP BY medium, device
HAVING users >= 1000
ORDER BY conversion_pct DESC;
