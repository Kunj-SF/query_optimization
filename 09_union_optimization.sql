-- 9. UNION ALL vs UNION: Using UNION ALL for better performance when duplicates are acceptable
-- UNION ALL is faster as it doesn't need to remove duplicates

-- UNION ALL - Faster, includes duplicates
SELECT name, price, stock FROM products WHERE name = 'Headphones'
UNION ALL
SELECT name, price, stock FROM products WHERE name = 'iPhone';

-- UNION - Slower, removes duplicates
SELECT name, price, stock FROM products WHERE name = 'Headphones'
UNION
SELECT name, price, stock FROM products WHERE name = 'iPhone';

-- Example with different tables
SELECT user_id, 'order' as transaction_type, total_price as amount 
FROM orders 
WHERE order_date >= '2024-01-01'
UNION ALL
SELECT user_id, 'refund' as transaction_type, -amount as amount 
FROM refunds 
WHERE refund_date >= '2024-01-01';

-- More complex example: Active and inactive products
SELECT 
    product_id,
    name,
    price,
    'active' as status
FROM products 
WHERE is_active = true
UNION ALL
SELECT 
    product_id,
    name,
    price,
    'inactive' as status
FROM products 
WHERE is_active = false;

-- When you need UNION (to remove duplicates)
-- This might be necessary when combining data that could have overlaps
SELECT email FROM users WHERE created_at > '2024-01-01'
UNION
SELECT email FROM newsletter_subscribers WHERE subscribed_at > '2024-01-01';

-- Performance tip: Use UNION ALL when you know there are no duplicates
-- or when duplicates are acceptable for your use case
