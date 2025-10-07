-- 11. INDEXED LOOKUPS: Fast single-record retrieval using primary key
-- Primary key lookups are the fastest possible queries

-- Primary key lookup on orders (fastest possible query)
SELECT * FROM orders 
WHERE order_id = '64ac5726-3387-4df0-bfff-5b0764af54fd';

-- Primary key lookup on users
SELECT * FROM users 
WHERE id = '6be299e6-80b7-4d73-befc-7ccf9c10eaad';

-- Primary key lookup on products
SELECT * FROM products 
WHERE product_id = 'a98cd79f-c1cd-4739-8a68-f20d499f588c';

-- Unique index lookup (almost as fast as primary key)
SELECT * FROM users 
WHERE email = 'user@example.com';

-- Multiple primary key lookups using IN clause
SELECT * FROM orders 
WHERE order_id IN (
    '64ac5726-3387-4df0-bfff-5b0764af54fd',
    '75bd6837-4498-5ef1-c000-6c1875b65ge8'
);

-- Foreign key lookup (uses automatically created index)
SELECT * FROM orders 
WHERE user_id = '6be299e6-80b7-4d73-befc-7ccf9c10eaad';

-- Composite key lookup with multiple conditions
SELECT * FROM order_details 
WHERE order_id = '64ac5726-3387-4df0-bfff-5b0764af54fd' 
    AND product_id = 'a98cd79f-c1cd-4739-8a68-f20d499f588c';

-- Range lookup with indexed column
SELECT * FROM orders 
WHERE order_date >= '2024-01-01' 
    AND order_date < '2024-02-01'
ORDER BY order_date;

-- Lookup with LIMIT for top-N queries
SELECT * FROM products 
WHERE is_active = true 
ORDER BY price DESC 
LIMIT 5;

-- EXISTS lookup (efficient for checking existence)
SELECT EXISTS(
    SELECT 1 FROM orders 
    WHERE user_id = '6be299e6-80b7-4d73-befc-7ccf9c10eaad'
) as has_orders;
