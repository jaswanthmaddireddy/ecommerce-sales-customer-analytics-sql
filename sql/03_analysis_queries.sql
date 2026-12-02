-- E-commerce Sales & Customer Analytics | MySQL 8.0+
USE ecommerce_analytics;

-- 1. Sanity checks: row counts
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments;

-- 2. Order status distribution
SELECT order_status, COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS pct_of_orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- 3. Monthly revenue from delivered orders
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS delivered_orders,
       ROUND(SUM(order_total), 2) AS revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- 4. Category performance: units and gross item sales after discounts
SELECT p.category,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS item_revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY item_revenue DESC;

-- 5. Top 10 products by delivered item revenue
SELECT p.product_name, p.category,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS item_revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY item_revenue DESC
LIMIT 10;

-- 6. Customer lifetime value proxy (delivered order value; not profit)
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       COUNT(o.order_id) AS delivered_orders,
       ROUND(SUM(o.order_total), 2) AS lifetime_order_value
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, customer_name
ORDER BY lifetime_order_value DESC
LIMIT 15;

-- 7. Repeat customers: at least two delivered orders
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       COUNT(*) AS delivered_orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, customer_name
HAVING COUNT(*) >= 2
ORDER BY delivered_orders DESC, customer_name;

-- 8. Average order value by month (delivered only)
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(order_total), 2) AS average_order_value
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- 9. Payment method success/failure/refund mix
SELECT payment_method, payment_status, COUNT(*) AS payment_count,
       ROUND(SUM(amount), 2) AS total_amount
FROM payments
GROUP BY payment_method, payment_status
ORDER BY payment_method, payment_status;

-- 10. Cancellation and return rates
SELECT
  COUNT(*) AS total_orders,
  SUM(order_status = 'Cancelled') AS cancelled_orders,
  ROUND(100.0 * SUM(order_status = 'Cancelled') / COUNT(*), 2) AS cancellation_pct,
  SUM(order_status = 'Returned') AS returned_orders,
  ROUND(100.0 * SUM(order_status = 'Returned') / COUNT(*), 2) AS return_pct
FROM orders;

-- 11. Revenue by state
SELECT c.state,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(o.order_total), 2) AS revenue
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.state
ORDER BY revenue DESC;

-- 12. Product ranking within each category (window function)
WITH product_sales AS (
  SELECT p.product_id, p.product_name, p.category,
         SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)) AS revenue
  FROM products p
  JOIN order_items oi ON oi.product_id = p.product_id
  JOIN orders o ON o.order_id = oi.order_id
  WHERE o.order_status = 'Delivered'
  GROUP BY p.product_id, p.product_name, p.category
)
SELECT category, product_name, ROUND(revenue, 2) AS revenue,
       DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_sales
ORDER BY category, category_rank;

-- 13. Month-over-month revenue change (CTE + LAG)
WITH monthly AS (
  SELECT DATE_FORMAT(order_date, '%Y-%m-01') AS month_start,
         SUM(order_total) AS revenue
  FROM orders
  WHERE order_status = 'Delivered'
  GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
),
with_previous AS (
  SELECT month_start, revenue,
         LAG(revenue) OVER (ORDER BY month_start) AS previous_month_revenue
  FROM monthly
)
SELECT DATE_FORMAT(month_start, '%Y-%m') AS order_month,
       ROUND(revenue, 2) AS revenue,
       ROUND(previous_month_revenue, 2) AS previous_month_revenue,
       ROUND(100.0 * (revenue - previous_month_revenue) / NULLIF(previous_month_revenue, 0), 2) AS mom_change_pct
FROM with_previous
ORDER BY month_start;

-- 14. Customers with no delivered orders (LEFT JOIN)
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       c.signup_date, c.city
FROM customers c
LEFT JOIN orders o
  ON o.customer_id = c.customer_id AND o.order_status = 'Delivered'
WHERE o.order_id IS NULL
ORDER BY c.signup_date;

-- 15. Data quality check: order totals compared with item totals + shipping.
-- Rounding can create tiny differences; review differences greater than 0.02.
SELECT o.order_id, o.order_total,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)) + o.shipping_fee, 2) AS calculated_total,
       ROUND(o.order_total - (SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)) + o.shipping_fee), 2) AS difference
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.order_total, o.shipping_fee
HAVING ABS(difference) > 0.02
ORDER BY ABS(difference) DESC;

-- 16. Optional: create a reusable view for delivered order revenue
CREATE OR REPLACE VIEW vw_delivered_order_revenue AS
SELECT o.order_id, o.order_date, c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       c.city, c.state, o.order_total
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered';

-- Use the view
SELECT state, COUNT(*) AS orders, ROUND(SUM(order_total), 2) AS revenue
FROM vw_delivered_order_revenue
GROUP BY state
ORDER BY revenue DESC;
