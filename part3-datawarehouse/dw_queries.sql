-- =============================================================
--  part3-datawarehouse/dw_queries.sql
--  Analytical Queries on the Retail Star Schema
-- =============================================================


-- Q1: Total sales revenue by product category for each month
--
--  Joins fact_sales → dim_date (for month/year) and dim_product (for category).
--  Groups by year + month so results are ordered chronologically.
--  Rounds revenue to 2 decimal places for readability.
-- -------------------------------------------------------------
SELECT
    dd.year                          AS sale_year,
    dd.month                         AS sale_month,
    dd.month_name                    AS month_name,
    dp.category                      AS product_category,
    SUM(fs.total_amount)             AS total_revenue,
    SUM(fs.units_sold)               AS total_units_sold,
    COUNT(fs.sale_id)                AS num_transactions
FROM
    fact_sales   fs
    JOIN dim_date    dd ON fs.date_key    = dd.date_key
    JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY
    dd.year,
    dd.month,
    dd.month_name,
    dp.category
ORDER BY
    dd.year,
    dd.month,
    dp.category;


-- Q2: Top 2 performing stores by total revenue
--
--  Joins fact_sales → dim_store to get store name and city.
--  Aggregates total revenue and transaction count per store.
--  LIMIT 2 returns the top 2 stores ranked by descending revenue.
-- -------------------------------------------------------------
SELECT
    ds.store_name                    AS store_name,
    ds.store_city                    AS city,
    SUM(fs.total_amount)             AS total_revenue,
    SUM(fs.units_sold)               AS total_units_sold,
    COUNT(fs.sale_id)                AS num_transactions,
    ROUND(SUM(fs.total_amount) /
          COUNT(fs.sale_id), 2)      AS avg_revenue_per_transaction
FROM
    fact_sales  fs
    JOIN dim_store ds ON fs.store_key = ds.store_key
GROUP BY
    ds.store_key,
    ds.store_name,
    ds.store_city
ORDER BY
    total_revenue DESC
LIMIT 2;


-- Q3: Month-over-month sales trend across all stores
--
--  Uses a CTE (monthly_revenue) to compute total revenue per month first.
--  Then applies LAG() window function to fetch the previous month's revenue,
--  calculates the absolute change and percentage change month-over-month.
--  NULL appears for the first month since it has no prior period to compare.
-- -------------------------------------------------------------
WITH monthly_revenue AS (
    SELECT
        dd.year                      AS sale_year,
        dd.month                     AS sale_month,
        dd.month_name                AS month_name,
        SUM(fs.total_amount)         AS total_revenue,
        SUM(fs.units_sold)           AS total_units_sold,
        COUNT(fs.sale_id)            AS num_transactions
    FROM
        fact_sales  fs
        JOIN dim_date dd ON fs.date_key = dd.date_key
    GROUP BY
        dd.year,
        dd.month,
        dd.month_name
)
SELECT
    sale_year,
    sale_month,
    month_name,
    total_revenue,
    total_units_sold,
    num_transactions,
    LAG(total_revenue) OVER (
        ORDER BY sale_year, sale_month
    )                                AS prev_month_revenue,
    ROUND(
        total_revenue - LAG(total_revenue) OVER (
            ORDER BY sale_year, sale_month
        ), 2
    )                                AS revenue_change,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (
            ORDER BY sale_year, sale_month
        )) / LAG(total_revenue) OVER (
            ORDER BY sale_year, sale_month
        ) * 100, 2
    )                                AS pct_change_mom
FROM
    monthly_revenue
ORDER BY
    sale_year,
    sale_month;