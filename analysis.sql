-- RETAIL SALES AND REVENUE ANALYSIS
-- MySQL 8+; run after database_setup.sql.
-- Synthetic 2025 orders. Each row represents one order of one product.
-- Revenue metrics include only completed orders; missing discounts mean zero.

-- DAY 1: DATA EXPLORATION
-- Q1: Total orders
SELECT COUNT(*) AS total_orders FROM retail_sales;

-- Q2: Unique customers (including cancelled orders)
SELECT COUNT(DISTINCT customer_id) AS total_customers FROM retail_sales;

-- Q3: Product categories
SELECT DISTINCT category FROM retail_sales ORDER BY category;

-- Q4: Dataset date range
SELECT MIN(order_date) AS first_order_date,
       MAX(order_date) AS last_order_date
FROM retail_sales;

-- Q5: Orders by region
SELECT region, COUNT(*) AS total_orders
FROM retail_sales GROUP BY region
ORDER BY total_orders DESC, region;

-- DAY 2: DATA QUALITY
-- Q6: Missing discounts
SELECT * FROM retail_sales WHERE discount IS NULL ORDER BY order_id;

-- Q7: Count missing discounts
SELECT COUNT(*) AS total_missing_discounts
FROM retail_sales WHERE discount IS NULL;

-- Q8: Replace missing discount in the output (preserve source data)
SELECT *, COALESCE(discount, 0) AS cleaned_discount
FROM retail_sales ORDER BY order_id;

-- Q9: Duplicate IDs (the table's primary key also prevents duplicates)
SELECT order_id, COUNT(*) AS duplicate_count
FROM retail_sales GROUP BY order_id HAVING COUNT(*) > 1;

-- Q10: Invalid quantities, prices or negative discounts
SELECT * FROM retail_sales
WHERE quantity <= 0 OR unit_price <= 0 OR discount < 0;

-- DAY 3: SALES KPIs
-- Q11: Gross revenue
SELECT SUM(quantity * unit_price) AS gross_revenue
FROM retail_sales WHERE status = 'Completed';

-- Q12: Net revenue
SELECT SUM(quantity * unit_price - COALESCE(discount, 0)) AS net_revenue
FROM retail_sales WHERE status = 'Completed';

-- Q13: Order counts and cancellation rate
SELECT COUNT(*) AS total_orders,
       SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed_orders,
       SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
       ROUND(100.0 * SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS cancellation_percentage
FROM retail_sales;

-- Q14: Average net order value
SELECT ROUND(AVG(quantity * unit_price - COALESCE(discount, 0)), 2) AS average_net_order_value
FROM retail_sales WHERE status = 'Completed';

-- Q15: Net revenue by category
SELECT category, SUM(quantity * unit_price - COALESCE(discount, 0)) AS net_revenue
FROM retail_sales WHERE status = 'Completed'
GROUP BY category ORDER BY net_revenue DESC, category;

-- DAY 4: CUSTOMER AND TIME-SERIES ANALYSIS
-- Q16: Top three customers
SELECT customer_id, SUM(quantity * unit_price - COALESCE(discount, 0)) AS total_revenue
FROM retail_sales WHERE status = 'Completed'
GROUP BY customer_id ORDER BY total_revenue DESC, customer_id LIMIT 3;

-- Q17: Repeat purchasers
SELECT customer_id, COUNT(*) AS completed_orders
FROM retail_sales WHERE status = 'Completed'
GROUP BY customer_id HAVING COUNT(*) > 1
ORDER BY completed_orders DESC, customer_id;

-- Q18: Monthly net revenue
SELECT YEAR(order_date) AS order_year, MONTH(order_date) AS order_month,
       SUM(quantity * unit_price - COALESCE(discount, 0)) AS net_revenue
FROM retail_sales WHERE status = 'Completed'
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;

-- Q19: Category ranks
SELECT category,
       SUM(quantity * unit_price - COALESCE(discount, 0)) AS net_revenue,
       DENSE_RANK() OVER (ORDER BY SUM(quantity * unit_price - COALESCE(discount, 0)) DESC) AS category_rank
FROM retail_sales WHERE status = 'Completed'
GROUP BY category ORDER BY category_rank, category;

-- Q20: Month-over-month revenue growth
-- Dataset has completed orders in every calendar month.
WITH order_revenue AS (
    SELECT YEAR(order_date) AS order_year, MONTH(order_date) AS order_month,
           SUM(quantity * unit_price - COALESCE(discount, 0)) AS net_revenue
    FROM retail_sales WHERE status = 'Completed'
    GROUP BY YEAR(order_date), MONTH(order_date)
)
SELECT order_year, order_month, net_revenue,
       LAG(net_revenue) OVER (ORDER BY order_year, order_month) AS previous_month_revenue,
       ROUND(100.0 * (net_revenue - LAG(net_revenue) OVER (ORDER BY order_year, order_month))
             / NULLIF(LAG(net_revenue) OVER (ORDER BY order_year, order_month), 0), 2) AS growth_percentage
FROM order_revenue ORDER BY order_year, order_month;

-- DAY 5: FINAL BUSINESS ANALYSIS
-- Q21: Top three products by net revenue
SELECT product_name, SUM(quantity * unit_price - COALESCE(discount, 0)) AS net_revenue
FROM retail_sales WHERE status = 'Completed'
GROUP BY product_name ORDER BY net_revenue DESC, product_name LIMIT 3;

-- Q22: Regional sales KPIs
SELECT region, SUM(quantity * unit_price - COALESCE(discount, 0)) AS total_net_revenue,
       COUNT(*) AS completed_order_count,
       ROUND(AVG(quantity * unit_price - COALESCE(discount, 0)), 2) AS average_net_order_value
FROM retail_sales WHERE status = 'Completed'
GROUP BY region ORDER BY total_net_revenue DESC, region;

-- Q23: Customers with above-average total spending (among completed-order customers)
WITH total_spending AS (
    SELECT customer_id, SUM(quantity * unit_price - COALESCE(discount, 0)) AS total_net_spending
    FROM retail_sales WHERE status = 'Completed' GROUP BY customer_id
)
SELECT customer_id, total_net_spending FROM total_spending
WHERE total_net_spending > (SELECT AVG(total_net_spending) FROM total_spending)
ORDER BY total_net_spending DESC, customer_id;

-- Q24: Category contribution percentage
WITH revenue AS (
    SELECT category, SUM(quantity * unit_price - COALESCE(discount, 0)) AS net_revenue
    FROM retail_sales WHERE status = 'Completed' GROUP BY category
)
SELECT category, net_revenue,
       ROUND(100.0 * net_revenue / NULLIF(SUM(net_revenue) OVER (), 0), 2) AS revenue_percentage
FROM revenue ORDER BY net_revenue DESC, category;

-- Q25: Highest-revenue products within each category (including ties)
WITH rank_num AS (
    SELECT category, product_name,
           SUM(quantity * unit_price - COALESCE(discount, 0)) AS net_revenue
    FROM retail_sales WHERE status = 'Completed'
    GROUP BY category, product_name
),
dense_value AS (
    SELECT category, product_name, net_revenue,
           DENSE_RANK() OVER (PARTITION BY category ORDER BY net_revenue DESC) AS product_rank
    FROM rank_num
)
SELECT category, product_name, net_revenue, product_rank
FROM dense_value WHERE product_rank = 1 ORDER BY category, product_name;
