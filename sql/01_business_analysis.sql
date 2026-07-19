USE ecommerce_analytics;

SHOW TABLES;
USE ecommerce_analytics;

SELECT COUNT(*) AS customers FROM customers;
SELECT COUNT(*) AS orders FROM orders;
SELECT COUNT(*) AS items FROM items;
SELECT COUNT(*) AS payments FROM payments;
SELECT COUNT(*) AS products FROM products;
SELECT COUNT(*) AS reviews FROM reviews;
SELECT COUNT(*) AS sellers FROM sellers;

-- Total revenue
SELECT SUM(payment_value) AS total_revenue
FROM payments;

-- Total orders received
SELECT COUNT(*) AS total_orders
FROM orders;

-- Average order value 
SELECT
(
    (SELECT SUM(payment_value) FROM payments) /
    (SELECT COUNT(*) FROM orders)
) AS average_order_value;

-- Monthly Revenue
SELECT
    YEAR(o.order_purchase_timestamp) AS year,
    MONTH(o.order_purchase_timestamp) AS month,
    SUM(p.payment_value) AS monthly_revenue
FROM orders o
JOIN payments p
ON o.order_id = p.order_id
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)
ORDER BY
    year,
    month;
    
-- Monthly orders
SELECT
    YEAR(order_purchase_timestamp) AS year,
    MONTH(order_purchase_timestamp) AS month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY
    YEAR(order_purchase_timestamp),
    MONTH(order_purchase_timestamp)
ORDER BY
    year,
    month;
    
-- Revenue by product category
SELECT
    pr.product_category_name_english,
    ROUND(SUM(pay.payment_value),2) AS total_revenue
FROM orders o
JOIN payments pay
    ON o.order_id = pay.order_id
JOIN items i
    ON o.order_id = i.order_id
JOIN products pr
    ON i.product_id = pr.product_id
GROUP BY pr.product_category_name_english
ORDER BY total_revenue DESC;

-- Top 10 best selling categories
SELECT
    pr.product_category_name_english,
    COUNT(i.product_id) AS products_sold
FROM items i
JOIN products pr
    ON i.product_id = pr.product_id
GROUP BY pr.product_category_name_english
ORDER BY products_sold DESC
LIMIT 10;

-- Revenue by state
SELECT
    c.customer_state,
    ROUND(SUM(pay.payment_value),2) AS revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN payments pay
    ON o.order_id = pay.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC;

-- Revenue growth %
SELECT
    YEAR(o.order_purchase_timestamp) AS year,
    ROUND(SUM(p.payment_value),2) AS revenue
FROM orders o
JOIN payments p
ON o.order_id = p.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY year;

-- Most used payment method
SELECT
    payment_type,
    COUNT(*) AS total_transactions
FROM payments
GROUP BY payment_type
ORDER BY total_transactions DESC;

-- Order status delivered
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Average delivery time
SELECT
ROUND(
AVG(DATEDIFF(order_delivered_customer_date,
             order_purchase_timestamp)),2
) AS avg_delivery_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;

-- Fastest and slowest delivery
SELECT
MIN(DATEDIFF(order_delivered_customer_date,
             order_purchase_timestamp)) AS fastest_delivery,

MAX(DATEDIFF(order_delivered_customer_date,
             order_purchase_timestamp)) AS slowest_delivery
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;

-- Orders delivered late
SELECT
COUNT(*) AS late_orders
FROM orders
WHERE order_delivered_customer_date >
      order_estimated_delivery_date;
      
-- Top 10 customers by orders
SELECT
customer_id,
COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id
ORDER BY total_orders DESC
LIMIT 10;

-- Repeat customers
SELECT
COUNT(*) AS repeat_customers
FROM
(
SELECT
customer_id,
COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(order_id) > 1
) t;

-- Top 10 selling products
SELECT
    p.product_category_name_english,
    COUNT(i.product_id) AS products_sold
FROM items i
JOIN products p
ON i.product_id = p.product_id
GROUP BY p.product_category_name_english
ORDER BY products_sold DESC
LIMIT 10;

-- Top 10 states by orders 
SELECT
    c.customer_state,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC;

-- Customer satisfaction
SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM reviews
GROUP BY review_score
ORDER BY review_score;