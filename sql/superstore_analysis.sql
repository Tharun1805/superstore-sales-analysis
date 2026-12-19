-- =====================================================
-- Superstore Sales Analysis (MySQL 8)
-- Tables: orders, returns, people
-- =====================================================
USE superstore_db;


-- ---------- A. Data quality checks ----------

-- 1. Row count, unique rows and date range
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT row_id) AS unique_rows,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM orders;

-- 2. Missing values in important columns
SELECT
    SUM(CASE WHEN customer_name IS NULL THEN 1 ELSE 0 END) AS missing_customer,
    SUM(CASE WHEN sales IS NULL THEN 1 ELSE 0 END) AS missing_sales,
    SUM(CASE WHEN profit IS NULL THEN 1 ELSE 0 END) AS missing_profit,
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS missing_order_date
FROM orders;


-- ---------- B. Overall performance ----------

-- 3. Total sales, profit and averages per product row
SELECT
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(AVG(profit), 2) AS average_profit
FROM orders;

-- 4. Yearly sales and profit
SELECT
    YEAR(order_date) AS sales_year,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY YEAR(order_date)
ORDER BY sales_year;

-- 5. Sales by calendar month (all years combined)
SELECT
    MONTHNAME(order_date) AS sales_month,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY MONTH(order_date);


-- ---------- C. Region and state ----------

-- 6. Sales and profit by region
SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY region
ORDER BY total_sales DESC;

-- 7. Top 10 states by sales
SELECT
    state,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY state
ORDER BY total_sales DESC
LIMIT 10;

-- 8. Loss-making states and provinces (CTE)
WITH state_summary AS (
    SELECT
        state,
        ROUND(SUM(sales), 2) AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit
    FROM orders
    GROUP BY state
)
SELECT *
FROM state_summary
WHERE total_profit < 0
ORDER BY total_profit;

-- 9. Average discount: selected high-sales states compared
SELECT
    state,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_percent,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
WHERE state IN ('California', 'New York', 'Texas', 'Ohio',
                'Pennsylvania', 'Illinois', 'Florida')
GROUP BY state
ORDER BY avg_discount_percent DESC;


-- ---------- D. Products and discounts ----------

-- 10. Sales, quantity and profit by category
SELECT
    category,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category
ORDER BY total_sales DESC;

-- 11. Sales and profit by sub-category
SELECT
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY sub_category
ORDER BY total_profit DESC;

-- 12. Top 10 products by sales
SELECT
    product_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 10;

-- 13. Top 10 loss-making products
SELECT
    product_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY product_name
HAVING SUM(profit) < 0
ORDER BY total_profit ASC
LIMIT 10;

-- 14. Top 3 products by sales in each category (window function)
WITH product_sales AS (
    SELECT
        category,
        product_name,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY category, product_name
),
ranked AS (
    SELECT
        category,
        product_name,
        total_sales,
        RANK() OVER (
            PARTITION BY category
            ORDER BY total_sales DESC
        ) AS sales_rank
    FROM product_sales
)
SELECT *
FROM ranked
WHERE sales_rank <= 3
ORDER BY category, sales_rank;

-- 15. Average, highest and lowest discount
SELECT
    ROUND(AVG(discount), 2) AS average_discount,
    MAX(discount) AS highest_discount,
    MIN(discount) AS lowest_discount
FROM orders;

-- 16. Profit at each discount level
-- An order can appear under more than one discount level
SELECT
    discount,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY discount
ORDER BY discount;


-- ---------- E. Customers ----------

-- 17. Top 10 customers by sales
SELECT
    customer_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY customer_name
ORDER BY total_sales DESC
LIMIT 10;

-- 18. Segment performance and average order value
SELECT
    segment,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM orders
GROUP BY segment
ORDER BY total_sales DESC;


-- ---------- F. Shipping ----------

-- 19. Orders and average shipping days by ship mode
SELECT
    ship_mode,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(AVG(DATEDIFF(ship_date, order_date)), 2) AS avg_shipping_days
FROM orders
GROUP BY ship_mode
ORDER BY avg_shipping_days;


-- ---------- G. Joins ----------

-- 20. Return rate by region (LEFT JOIN)
SELECT
    o.region,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.order_id) AS returned_orders,
    ROUND(COUNT(DISTINCT r.order_id) * 100.0
          / COUNT(DISTINCT o.order_id), 2) AS return_rate
FROM orders o
LEFT JOIN returns r
    ON o.order_id = r.order_id
GROUP BY o.region
ORDER BY return_rate DESC;

-- 21. Sales, profit and margin by regional manager (INNER JOIN)
SELECT
    p.regional_manager,
    o.region,
    ROUND(SUM(o.sales), 2) AS total_sales,
    ROUND(SUM(o.profit), 2) AS total_profit,
    ROUND(SUM(o.profit) / SUM(o.sales) * 100, 2) AS profit_margin
FROM orders o
INNER JOIN people p
    ON o.region = p.region
GROUP BY p.regional_manager, o.region
ORDER BY total_profit DESC;
SELECT
    region,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_percent,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin
FROM orders
GROUP BY region
ORDER BY profit_margin;
