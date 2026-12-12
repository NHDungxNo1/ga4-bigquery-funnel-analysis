-- 05: Validation — does order-level revenue match the sum of item-level revenue?
-- Technique: UNNEST the nested GA4 items array inside a correlated subquery
WITH purchases AS (
  SELECT
    ecommerce.transaction_id,
    ecommerce.purchase_revenue_in_usd AS order_revenue,
    (SELECT SUM(i.item_revenue_in_usd) FROM UNNEST(items) i) AS item_revenue
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase'
)
SELECT
  COUNT(*)                       AS purchase_events,
  COUNT(DISTINCT transaction_id) AS transactions,
  ROUND(SUM(order_revenue), 0)   AS order_level_revenue,
  ROUND(SUM(item_revenue), 0)    AS item_level_revenue,
  ROUND(100 * (SUM(order_revenue) - SUM(item_revenue)) / SUM(order_revenue), 2) AS pct_difference,
  COUNTIF(ABS(IFNULL(order_revenue, 0) - IFNULL(item_revenue, 0)) > 0.01) AS mismatched_events
FROM purchases;
