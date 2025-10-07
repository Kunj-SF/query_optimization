-- 10. EFFICIENT JOINS: Using proper JOIN syntax with indexed columns
-- INNER JOIN on foreign key columns (automatically indexed) for optimal performance

-- Basic INNER JOIN with indexed foreign keys
SELECT 
    u.name as user_name, 
    o.order_id,
    o.total_price,
    o.order_date
FROM users u  
INNER JOIN orders o ON u.id = o.user_id  
ORDER BY u.name ASC;

-- JOIN with multiple tables
SELECT 
    u.name as user_name,
    p.name as product_name,
    o.quantity,
    o.total_price,
    o.order_date
FROM users u
INNER JOIN orders o ON u.id = o.user_id
INNER JOIN products p ON p.product_id = o.product_id
WHERE o.order_date >= '2024-01-01'
ORDER BY o.order_date DESC;

-- LEFT JOIN to include users without orders
SELECT 
    u.name as user_name,
    COUNT(o.order_id) as total_orders,
    COALESCE(SUM(o.total_price), 0) as total_spent
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name
ORDER BY total_spent DESC;

-- Efficient JOIN with WHERE conditions on indexed columns
SELECT 
    u.name,
    p.name as product_name,
    o.quantity
FROM users u
INNER JOIN orders o ON u.id = o.user_id
INNER JOIN products p ON p.product_id = o.product_id
WHERE u.is_active = true 
    AND p.is_active = true
    AND o.order_date >= CURRENT_DATE - INTERVAL '30 days';

-- JOIN with aggregation
SELECT 
    p.name as product_name,
    COUNT(o.order_id) as times_ordered,
    SUM(o.quantity) as total_quantity_sold,
    AVG(o.total_price) as avg_order_value
FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id
GROUP BY p.product_id, p.name
HAVING COUNT(o.order_id) > 0
ORDER BY times_ordered DESC;

-- Self-join example (finding users from same domain)
SELECT 
    u1.name as user1,
    u2.name as user2,
    SPLIT_PART(u1.email, '@', 2) as domain
FROM users u1
INNER JOIN users u2 ON SPLIT_PART(u1.email, '@', 2) = SPLIT_PART(u2.email, '@', 2)
WHERE u1.id < u2.id  -- Avoid duplicate pairs
ORDER BY domain, u1.name;
