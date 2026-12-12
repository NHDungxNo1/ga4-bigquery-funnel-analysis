# E-commerce Funnel & Retention Analysis (GA4 · BigQuery SQL)

SQL analysis of **4.3M Google Analytics 4 events from ~270K users** of the Google Merchandise Store (Nov 2020 – Jan 2021), run in **Google BigQuery**. The goal: find where shoppers drop out of the purchase funnel, which acquisition channels bring buyers (not just visitors), and how well the store retains new users.

**Data:** [`bigquery-public-data.ga4_obfuscated_sample_ecommerce`](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset), Google's public GA4 export (one table per day, one row per event, with nested `event_params` and `items` arrays).

## Key findings

### 1. Most shoppers are lost before the cart
| Step | Users | Conversion from previous step |
|---|---:|---:|
| View item | 61,252 | — |
| Add to cart | 12,545 | **20.5%** |
| Begin checkout | 9,715 | 77.4% |
| Add payment info | 5,751 | 59.2% |
| Purchase | 4,419 | 76.8% |

- Only **7.2%** of users who view a product end up buying.
- **79.5% of product viewers never add to cart**, the single largest leak.
- **41% of checkouts drop before payment info**, the second-largest leak, which points to friction in the payment step.

### 2. Referral traffic converts best; paid search converts worst
| Channel (first touch) | Users | Buyers | Conversion | Revenue / user |
|---|---:|---:|---:|---:|
| Referral | 41,559 | 923 | **2.22%** | **$1.98** |
| Direct `(none)` | 63,556 | 985 | 1.55% | $1.18 |
| Organic search | 98,659 | 1,278 | 1.30% | $0.98 |
| Paid search `cpc` | 13,086 | 150 | 1.15% | $0.94 |

- Referral visitors convert **1.9× better** than paid-search visitors and bring **2.1× the revenue per user**.
- Organic search brings in the most users but converts below average.
- **Device doesn't explain the gap.** Within each channel, mobile and desktop convert at nearly the same rate.

*(Excludes the anonymized `(data deleted)` and `<Other>` rows. See `results/channel_device.csv` for the full output.)*

### 3. Retention is low, and holiday shoppers return least
| New-user cohorts | Users | Week-1 retention |
|---|---:|---:|
| November (5 weeks) | 95,783 | **5.9%** |
| December (4 weeks) | 87,591 | **3.0%** |
| January (3 full weeks) | 65,008 | 3.6% |
| All 12 cohorts | 248,382 | 4.3% |

- About **96% of new users don't return the following week**, so the store depends heavily on new traffic.
- December brought the largest wave of new users (28K in the week of Dec 6), but they returned at **about half the rate** of November's cohorts.

### 4. Data validation
- Order-level revenue (**$362,165**) and item-level revenue summed via `UNNEST(items)` (**$362,110**) agree within **0.02%**. However, **1,001 individual purchase events** don't match, so the differences mostly cancel out in the totals.
- There are **5,692 purchase events but only 4,452 unique transaction IDs**. This could mean duplicate purchase events or missing IDs. Next step: deduplicate by `transaction_id` before reporting revenue.

## Recommendations
1. **Product pages:** test changes on product detail pages (pricing visibility, reviews, shipping info), because that's where the funnel loses the most users.
2. **Payment step:** look into why 41% of users who start checkout don't add payment info. Possible fixes include express payment options and fewer form fields.
3. **Channel budget:** shift spend toward referral partnerships and review paid-search targeting, which brings the lowest-value traffic.
4. **Retention:** set up post-holiday re-engagement campaigns, such as email or remarketing, aimed at the December cohorts.

## Queries
| File | What it does | SQL techniques |
|---|---|---|
| [`01_explore.sql`](queries/01_explore.sql) | Event and user counts by event type | Wildcard tables, `_TABLE_SUFFIX` |
| [`02_funnel.sql`](queries/02_funnel.sql) | 5-step purchase funnel | CTE, conditional aggregation `COUNT(DISTINCT IF(...))` |
| [`03_channel_device.sql`](queries/03_channel_device.sql) | Conversion and revenue by channel × device | User-level rollup CTE, `ANY_VALUE`, `HAVING` |
| [`04_retention.sql`](queries/04_retention.sql) | Weekly cohort retention | Multiple CTEs, `DATE_TRUNC`, `DATE_DIFF`, joins |
| [`05_validation.sql`](queries/05_validation.sql) | Order- vs item-level revenue reconciliation | `UNNEST` on nested arrays, correlated subquery, `COUNTIF` |

Query outputs are saved in [`results/`](results/).

## Limitations
- The dataset is **obfuscated** by Google: some values appear as `(data deleted)` or `<Other>`, and the numbers aren't fully internally consistent.
- `traffic_source` in the GA4 export is the user's **first-touch** channel, not the session's channel.
- Cohorts near the end of the date range are **truncated**: the data ends Jan 31, 2021. The last cohort weeks are excluded from the retention averages.
- The funnel counts users who triggered each event at any point in the period. It doesn't enforce the order of steps within a session.

## Reproduce
1. Open the [BigQuery console](https://console.cloud.google.com/bigquery). The free BigQuery Sandbox works, and no billing is required.
2. Paste any file from `queries/` and run it. Each query processes about 140–220 MB.
