SELECT 
    c.customer_state,
    ROUND(SUM(oi.price), 2) AS gmv,
    RANK() OVER (ORDER BY SUM(oi.price) DESC) AS gmv_rank
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY gmv_rank

SELECT order_purchase_timestamp 
FROM orders 
LIMIT 10;

SELECT 
    week,
    gmv,
    LAG(gmv) OVER (ORDER BY week) AS last_week_gmv,
    ROUND((gmv - LAG(gmv) OVER (ORDER BY week)) / 
           LAG(gmv) OVER (ORDER BY week) * 100, 2) AS growth_rate
FROM (
    SELECT 
        strftime('%Y-%W', order_purchase_timestamp) AS week,
        ROUND(SUM(oi.price), 2) AS gmv
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY week
)
ORDER BY week

SELECT
    customer_unique_id,
    MIN(strftime('%Y-%m', order_purchase_timestamp)) AS first_month
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY customer_unique_id

WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(strftime('%Y-%m', o.order_purchase_timestamp)) AS first_month
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
),
next_month_purchase AS (
    SELECT DISTINCT
        c.customer_unique_id,
        strftime('%Y-%m', o.order_purchase_timestamp) AS purchase_month
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
)
SELECT
    f.first_month,
    COUNT(DISTINCT f.customer_unique_id) AS total_users,
    COUNT(DISTINCT n.customer_unique_id) AS retained_users,
    ROUND(COUNT(DISTINCT n.customer_unique_id) * 100.0 / 
          COUNT(DISTINCT f.customer_unique_id), 2) AS retention_rate
FROM first_purchase f
LEFT JOIN next_month_purchase n 
    ON f.customer_unique_id = n.customer_unique_id
    AND n.purchase_month = strftime('%Y-%m', date(f.first_month || '-01', '+1 month'))
GROUP BY f.first_month
ORDER BY f.first_month