# Capstone 1: Late Delivery Analysis

## Business question
How serious is the late delivery problem, when does it peak, and which product categories are affected most?

## Dataset
Olist Brazilian E-Commerce public dataset (delivered orders with a delivery date: 96,470 orders).

## Tools
PostgreSQL, pgAdmin4, Git

## Key findings
- 6,534 orders (6.77%) arrived after the estimated date, and 43.8% of those were more than 7 days late.
- Late rates peak for orders placed in Nov 2017 (12.40%), Feb 2018 (14.13%) and Mar 2018 (18.96%), other months stay below 7.5%.
- Late rates are fairly uniform across large categories (4.32%-8.05%), which points to a platform-wide cause rather than a single category (hypothesis, not tested).
- Estimates are loose: about 92% of orders arrive earlier than estimated, so a low late rate does not mean fast delivery (median delivery time is 10 days, and 1 of 10 orders takes more than 23 days).

## Charts
![Late order rate by purchase month](images/late_pct_per_month.png)

![Late order rate by product category](images/late_per_category.png)

![Retention Heatmap](images/retention_heatmap.png)

## Approach
1. Define scope and "late" (delivered date vs. estimated date, in calendar days).
2. Check quality and anomalies.
3. Measure late rate, severity, and distribution.
4. Break down by purchase month and by product category.

Full definition, sanity checks, findings and limitations are documented in [Analisa_Keterlambatan.sql](Analisa_Keterlambatan.sql).

## Limitations
- Orders still undelivered at the end of the dataset are not counted, so the latest month may be understated.
- Months with fewer than 500 orders and categories with fewer than 500 orders are not used for conclusions.
- Orders with multiple categories are counted in each category.

## Future work
Separate slower deliveries from tighter estimates, category x month breakdown, customer region, and review scores.