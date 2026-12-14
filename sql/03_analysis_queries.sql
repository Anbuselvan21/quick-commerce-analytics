-- Quick Commerce Analytics: analysis queries (results exported to CSV for Excel and Power BI)
USE instacart;

-- 1. Orders by hour of day
SELECT order_hour_of_day, COUNT(*) AS orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY order_hour_of_day;

-- 2. Orders by day of week (0 to 6; the dataset does not say which day is 0)
SELECT order_dow, COUNT(*) AS orders
FROM orders
GROUP BY order_dow
ORDER BY order_dow;

-- 3. Day vs hour (heatmap data)
SELECT order_dow, order_hour_of_day, COUNT(*) AS orders
FROM orders
GROUP BY order_dow, order_hour_of_day;

-- 4. Days between orders (30 means 30 days or more)
SELECT days_since_prior_order, COUNT(*) AS orders
FROM orders
WHERE days_since_prior_order IS NOT NULL
GROUP BY days_since_prior_order
ORDER BY days_since_prior_order;

-- 5. Top 500 products with reorder rate (used for the ABC analysis in Excel)
SELECT p.product_name,
       COUNT(*) AS times_ordered,
       SUM(op.reordered) AS reordered_items,
       ROUND(100.0 * SUM(op.reordered) / COUNT(*), 1) AS reorder_pct
FROM order_products_train op
JOIN products p ON op.product_id = p.product_id
GROUP BY p.product_name
ORDER BY times_ordered DESC
LIMIT 500;

-- 6. Department summary
SELECT d.department,
       COUNT(*) AS items_sold,
       SUM(op.reordered) AS reordered_items,
       ROUND(100.0 * SUM(op.reordered) / COUNT(*), 1) AS reorder_pct
FROM order_products_train op
JOIN products p ON op.product_id = p.product_id
JOIN departments d ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY items_sold DESC;

-- 7. Top 3 products in each department (window function)
SELECT * FROM (
  SELECT d.department, p.product_name, COUNT(*) AS cnt,
         RANK() OVER (PARTITION BY d.department ORDER BY COUNT(*) DESC) AS rnk
  FROM order_products_train op
  JOIN products p ON op.product_id = p.product_id
  JOIN departments d ON p.department_id = d.department_id
  GROUP BY d.department, p.product_name
) x
WHERE rnk <= 3;

-- 8. Prior orders placed by customers at the time of the order
SELECT order_number, COUNT(*) AS orders
FROM orders
GROUP BY order_number
ORDER BY order_number;

-- 9. Headline numbers (KPI cards)
SELECT
  (SELECT COUNT(*) FROM orders) AS total_orders,
  (SELECT COUNT(*) FROM order_products_train) AS total_items,
  ROUND((SELECT COUNT(*) FROM order_products_train) /
        (SELECT COUNT(DISTINCT order_id) FROM order_products_train), 1) AS avg_basket_size,
  ROUND(100.0 * (SELECT SUM(reordered) FROM order_products_train) /
        (SELECT COUNT(*) FROM order_products_train), 1) AS overall_reorder_pct;

-- 10. Products bought together (self join, run on a SAMPLE of orders: order_id < 300000)
WITH pairs AS (
  SELECT a.product_id AS p1, b.product_id AS p2, COUNT(*) AS together
  FROM order_products_train a
  JOIN order_products_train b
    ON a.order_id = b.order_id AND a.product_id < b.product_id
  WHERE a.order_id < 300000
  GROUP BY a.product_id, b.product_id
  ORDER BY together DESC
  LIMIT 15
)
SELECT pr1.product_name AS product_a, pr2.product_name AS product_b, together
FROM pairs
JOIN products pr1 ON pairs.p1 = pr1.product_id
JOIN products pr2 ON pairs.p2 = pr2.product_id;
