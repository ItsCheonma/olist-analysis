# Olist Analysis

SQL analysis of a Brazilian e-commerce dataset to answer three business questions:
1. Which product categories generate the most revenue?
2. How often are orders delivered late, and in which categories?
3. What share of customers make repeat purchases?

## Summary for Management

**Key findings**

1. **Revenue is spread across many categories.** The largest category, 'health_beauty', brings in BRL 1,233,131.72 or 9.45% of total revenue. Revenue is item price only and excludes freight.
2. **About 1 in 15 orders arrives lates.** Of 96,470 delivered orders, 6,534 (6.77%) were delivered after the estimated delivery date.
3. **Late deliveries concentrate in one month, not one category.** March 2018 had 1,328 late orders out of 7,003 (18.96%), almost three times the overall rate. The category with the most late orders is 'bed_bath_table' (689 if 9,272 orders, 7.43&), but its rate is only slightly above average, so this mostly reflects its large order volume.
4. **Customers rarely come back.** Only 2,997 customers (3.12%) ever placed more than one order, and just 0.48% bought again in the month right after their first purchase (420 of 86,950 customers, cohorts January 2017 to July 2018). Repeat purchases do happen, but usually well after the first month.

**Recommendations**

1. Investigate what drove the March 2018 spike (logistics capacity, regions, or specific sellers) and consider more realistic delivery estimates for similar periods.
2. Most customers buy only once, so a repeat-purchase program (for example, a post-purchase cupon) is worth testing, starting with the highest_revenue categories.

## Method and Definitions
- **Orders:** only orders with status 'delivered' are included in all analyses.
- **Late order:** delivered after the estimated delivery dates.
- **Revenue:** sum of item price ('order_items.price), excluding freight. Product categories are translated to English with the category translation table.
- **Customer:** identified by 'customer_unique_id', not 'customer_id', because 'customer_id' changes with every order.
- **Repeat purchase rate:** customers with more than one delivered order divided by all customers.
- **Cohort retention:** customers are grouped by the month of their first purchase (cohort). Retention for month N is the share of a cohort that purchased again exactly N months later.
- **Month-1 retention (0.48%):** weighted across cohorts (total customers active in month 1 divided by total cohort size in month 0), not a simple average of cohort percentages. Cohorts before January 2017 are excluded because they contain only a handful of customers. The August 2018 cohort is excluded because its month 1 falls outside the data.

## Limitations
- Findings are descriptive. For example, the March 2018 spike is identified but its cause is not tested.
- The category with most late orders is driven partly by volume. Per-category late rates should be compared before drawing conclusions about specific categories.
- Revenue excludes freight and covers delivered orders only.
- Month-1 retention covers only the next calendar month, so it understates how many customers eventually return (see the 3.12% repeat rate).

## Repository Structure

```
capstone-1-keterlambatan/
├── Analisa_Keterlambatan.sql       Late delivery analysis and revenue per category
├── Analisa_Cohort_Retention.sql    Cohort retention and repeat purchase rate
├── images/                         Charts used in this README
└── README.md
```

## Dataset
Brazilian E-Commerce Public Dataset by Olist (Kaggle): <https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce>
The raw CSV files are not included in this repository. Download them from the link above.

## Tools
PostgreSQL, pgAdmin4, Git/GitHub
