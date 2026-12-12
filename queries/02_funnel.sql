-- 02: 5-step purchase funnel — unique users reaching each step and step-to-step conversion
-- Technique: conditional aggregation (COUNT(DISTINCT IF(...))) counts every step in one pass
WITH funnel AS (
  SELECT
    COUNT(DISTINCT IF(event_name = 'view_item',        user_pseudo_id, NULL)) AS s1_view_item,
    COUNT(DISTINCT IF(event_name = 'add_to_cart',      user_pseudo_id, NULL)) AS s2_add_to_cart,
    COUNT(DISTINCT IF(event_name = 'begin_checkout',   user_pseudo_id, NULL)) AS s3_checkout,
    COUNT(DISTINCT IF(event_name = 'add_payment_info', user_pseudo_id, NULL)) AS s4_payment,
    COUNT(DISTINCT IF(event_name = 'purchase',         user_pseudo_id, NULL)) AS s5_purchase
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)
SELECT
  *,
  ROUND(100 * s2_add_to_cart / s1_view_item, 1)  AS view_to_cart_pct,
  ROUND(100 * s3_checkout    / s2_add_to_cart, 1) AS cart_to_checkout_pct,
  ROUND(100 * s4_payment     / s3_checkout, 1)    AS checkout_to_payment_pct,
  ROUND(100 * s5_purchase    / s4_payment, 1)     AS payment_to_purchase_pct,
  ROUND(100 * s5_purchase    / s1_view_item, 2)   AS overall_conversion_pct
FROM funnel;
