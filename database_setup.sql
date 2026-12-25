-- Retail Sales Portfolio | Synthetic data, not actual company transactions.
-- MySQL 8+ | One row per order; one product per order.
-- Run in a NEW online editor or empty database. This script creates retail_sales.
-- NULL discount represents no discount for this exercise.

CREATE TABLE retail_sales (
    order_id INT PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    region VARCHAR(50) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    discount DECIMAL(10,2),
    status VARCHAR(20) NOT NULL
);

INSERT INTO retail_sales
    (order_id, order_date, customer_id, product_name, category, region,
     quantity, unit_price, discount, status)
WITH digits AS (
    SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
    UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
    UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
),
numbers AS (
    SELECT 1 + a.d + 10 * b.d + 100 * c.d AS n
    FROM digits a CROSS JOIN digits b CROSS JOIN digits c
),
catalog AS (
    SELECT 1 AS product_id, 'Laptop' AS product_name, 'Electronics' AS category, 800.00 AS unit_price
    UNION ALL SELECT 2, 'Mouse', 'Electronics', 25.00
    UNION ALL SELECT 3, 'Keyboard', 'Electronics', 45.00
    UNION ALL SELECT 4, 'Monitor', 'Electronics', 220.00
    UNION ALL SELECT 5, 'Chair', 'Furniture', 120.00
    UNION ALL SELECT 6, 'Desk', 'Furniture', 250.00
    UNION ALL SELECT 7, 'Bookshelf', 'Furniture', 150.00
    UNION ALL SELECT 8, 'Bed Frame', 'Furniture', 350.00
    UNION ALL SELECT 9, 'Shirt', 'Clothing', 30.00
    UNION ALL SELECT 10, 'Jeans', 'Clothing', 50.00
    UNION ALL SELECT 11, 'Jacket', 'Clothing', 90.00
    UNION ALL SELECT 12, 'Sneakers', 'Clothing', 75.00
    UNION ALL SELECT 13, 'Blender', 'Home and Kitchen', 65.00
    UNION ALL SELECT 14, 'Cookware Set', 'Home and Kitchen', 110.00
    UNION ALL SELECT 15, 'Coffee Maker', 'Home and Kitchen', 85.00
    UNION ALL SELECT 16, 'Dinnerware Set', 'Home and Kitchen', 55.00
    UNION ALL SELECT 17, 'Yoga Mat', 'Sports and Outdoors', 30.00
    UNION ALL SELECT 18, 'Dumbbell Set', 'Sports and Outdoors', 80.00
    UNION ALL SELECT 19, 'Backpack', 'Sports and Outdoors', 45.00
    UNION ALL SELECT 20, 'Water Bottle', 'Sports and Outdoors', 20.00
),
order_details AS (
    SELECT n,
           1 + MOD((n - 1) * 47 + 17, 150) AS customer_id,
           1 + MOD(CRC32(CONCAT('product-', n)), 20) AS product_id,
           DATE_ADD('2025-01-01', INTERVAL MOD(CRC32(CONCAT('date-', n)), 365) DAY) AS order_date,
           1 + MOD(CRC32(CONCAT('qty-', n)), 5) AS quantity,
           MOD(CRC32(CONCAT('discount-', n)), 10) AS discount_code,
           MOD(CRC32(CONCAT('status-', n)), 100) AS status_code
    FROM numbers
)
SELECT o.n AS order_id, o.order_date, o.customer_id,
       p.product_name, p.category,
       CASE MOD(o.customer_id - 1, 4)
           WHEN 0 THEN 'East'
           WHEN 1 THEN 'West'
           WHEN 2 THEN 'North'
           ELSE 'South'
       END,
       o.quantity, p.unit_price,
       CASE
           WHEN o.discount_code = 0 THEN NULL
           WHEN o.discount_code <= 5 THEN 0
           ELSE ROUND(o.quantity * p.unit_price * (o.discount_code - 5) * 0.05, 2)
       END,
       CASE WHEN o.status_code < 12 THEN 'Cancelled' ELSE 'Completed' END
FROM order_details o
JOIN catalog p ON o.product_id = p.product_id;

-- Confirm that the dataset loaded successfully.
SELECT COUNT(*) AS total_orders,
       COUNT(DISTINCT customer_id) AS total_customers,
       COUNT(DISTINCT product_name) AS total_products,
       COUNT(DISTINCT category) AS total_categories,
       COUNT(DISTINCT region) AS total_regions,
       COUNT(DISTINCT YEAR(order_date) * 100 + MONTH(order_date)) AS months_covered
FROM retail_sales;
