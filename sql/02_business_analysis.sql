-- ============================================================================
-- Superstore Sales Analytics - Business Analysis Queries
-- Compatible with PostgreSQL / ANSI SQL
-- Table: superstore_sales (loaded from data/superstore_cleaned.csv)
-- ============================================================================

-- 1. Executive KPI Summary
SELECT
    COUNT(*) AS total_line_items,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS overall_profit_margin_pct,
    ROUND(AVG(shipping_days), 2) AS avg_shipping_days,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_transactions,
    ROUND(
        (SUM(CASE WHEN profit < 0 THEN 1.0 ELSE 0.0 END) / COUNT(*)) * 100,
        2
    ) AS loss_rate_pct
FROM superstore_sales;


-- 2. Yearly & Quarterly Seasonal Performance
SELECT
    order_year,
    order_quarter,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY order_year, order_quarter
ORDER BY order_year, order_quarter;


-- 3. Seasonal Pattern by Calendar Month (Aggregated Across All Years)
SELECT
    order_month_number,
    order_month_name,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(sales), 2) AS avg_line_sales,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY order_month_number, order_month_name
ORDER BY order_month_number;


-- 4. Monthly Sales Trend with Month-over-Month Growth & Running Total
WITH monthly_metrics AS (
    SELECT
        order_month,
        COUNT(DISTINCT order_id) AS orders,
        ROUND(SUM(sales), 2) AS monthly_sales,
        ROUND(SUM(profit), 2) AS monthly_profit
    FROM superstore_sales
    GROUP BY order_month
)
SELECT
    order_month,
    orders,
    monthly_sales,
    monthly_profit,
    SUM(monthly_sales) OVER (ORDER BY order_month) AS cumulative_sales,
    ROUND(
        ((monthly_sales - LAG(monthly_sales) OVER (ORDER BY order_month))
         / NULLIF(LAG(monthly_sales) OVER (ORDER BY order_month), 0)) * 100,
        2
    ) AS mom_sales_growth_pct
FROM monthly_metrics
ORDER BY order_month;


-- 5. Regional Profitability Analysis
SELECT
    region,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(
        (SUM(CASE WHEN profit < 0 THEN 1.0 ELSE 0.0 END) / COUNT(*)) * 100,
        2
    ) AS loss_rate_pct
FROM superstore_sales
GROUP BY region
ORDER BY total_profit DESC;


-- 6. Top 10 & Bottom 5 States by Total Profit
-- Top 10 Most Profitable States
SELECT
    state,
    region,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY state, region
ORDER BY total_profit DESC
LIMIT 10;

-- Bottom 5 Loss-Making States
SELECT
    state,
    region,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY state, region
ORDER BY total_profit ASC
LIMIT 5;


-- 7. Category & Sub-Category Performance
SELECT
    category,
    sub_category,
    COUNT(*) AS line_items,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_pct,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_records
FROM superstore_sales
GROUP BY category, sub_category
ORDER BY total_profit DESC;


-- 8. Discount Impact & Loss Risk Analysis
SELECT
    discount,
    COUNT(*) AS records,
    ROUND(AVG(sales), 2) AS avg_sales,
    ROUND(AVG(profit), 2) AS avg_profit,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_records,
    ROUND(
        (SUM(CASE WHEN profit < 0 THEN 1.0 ELSE 0.0 END) / COUNT(*)) * 100,
        2
    ) AS loss_rate_pct
FROM superstore_sales
GROUP BY discount
ORDER BY discount;


-- 9. High-Loss Sub-Category & Discount Breakdown (Machines & Supplies)
SELECT
    sub_category,
    discount,
    COUNT(*) AS records,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS avg_profit,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_records,
    ROUND(
        (SUM(CASE WHEN profit < 0 THEN 1.0 ELSE 0.0 END) / COUNT(*)) * 100,
        2
    ) AS loss_rate_pct
FROM superstore_sales
WHERE sub_category IN ('Machines', 'Supplies', 'Tables', 'Bookcases')
GROUP BY sub_category, discount
ORDER BY sub_category, discount;


-- 10. Customer Segment Performance
SELECT
    segment,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0), 2) AS avg_order_value,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(
        (SUM(CASE WHEN profit < 0 THEN 1.0 ELSE 0.0 END) / COUNT(*)) * 100,
        2
    ) AS loss_rate_pct
FROM superstore_sales
GROUP BY segment
ORDER BY total_profit DESC;


-- 11. Top 10 Customers by Total Profit
SELECT
    customer_id,
    customer_name,
    segment,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY customer_id, customer_name, segment
ORDER BY total_profit DESC
LIMIT 10;


-- 12. Shipping Mode Performance & Delivery Speed
SELECT
    ship_mode,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(AVG(shipping_days), 2) AS avg_shipping_days,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY ship_mode
ORDER BY total_orders DESC;
