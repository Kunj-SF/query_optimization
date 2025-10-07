-- 12. SUBQUERY OPTIMIZATION: Correlated subquery example
-- Note: These could be optimized with window functions or JOINs for large datasets

-- Correlated subquery: Find users with total orders > 4000
-- Consider creating an index on orders(user_id, total_price) for better performance
SELECT u.id, u.name
FROM users u
WHERE (
    SELECT SUM(total_price)
    FROM orders o
    WHERE o.user_id = u.id
) > 4000;

-- Alternative using JOIN (often more efficient)
SELECT DISTINCT u.id, u.name
FROM users u
INNER JOIN (
    SELECT user_id, SUM(total_price) as total_spent
    FROM orders
    GROUP BY user_id
    HAVING SUM(total_price) > 4000
) o ON u.id = o.user_id;

-- Subquery with EXISTS (efficient for checking existence)
SELECT u.id, u.name
FROM users u
WHERE EXISTS (
    SELECT 1 
    FROM orders o 
    WHERE o.user_id = u.id 
        AND o.order_date >= CURRENT_DATE - INTERVAL '30 days'
);

-- NOT EXISTS subquery (find users without orders)
SELECT u.id, u.name
FROM users u
WHERE NOT EXISTS (
    SELECT 1 
    FROM orders o 
    WHERE o.user_id = u.id
);

-- Subquery in SELECT clause (scalar subquery)
SELECT 
    u.id,
    u.name,
    (SELECT COUNT(*) FROM orders o WHERE o.user_id = u.id) as order_count,
    (SELECT MAX(order_date) FROM orders o WHERE o.user_id = u.id) as last_order_date
FROM users u;

-- Window function alternative (often more efficient than correlated subqueries)
SELECT 
    u.id,
    u.name,
    COUNT(o.order_id) OVER (PARTITION BY u.id) as order_count,
    SUM(o.total_price) OVER (PARTITION BY u.id) as total_spent
FROM users u
LEFT JOIN orders o ON u.id = o.user_id;

-- Subquery with ANY/ALL
SELECT p.name, p.price
FROM products p
WHERE p.price > ANY (
    SELECT AVG(total_price) 
    FROM orders 
    GROUP BY user_id
);

-- IN subquery (consider using JOIN for better performance with large datasets)
SELECT *
FROM products p
WHERE p.product_id IN (
    SELECT DISTINCT product_id 
    FROM orders 
    WHERE order_date >= CURRENT_DATE - INTERVAL '7 days'
);
