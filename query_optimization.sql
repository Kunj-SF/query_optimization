-- 1. QUERY ANALYSIS: Using EXPLAIN ANALYZE to understand query performance
-- This shows the actual execution plan and timing for optimization analysis
explain analyze  select * from users where name = 'kana';

explain analyze type json select * from users where name = 'kana';  

-- Basic select query (can be slow without proper indexing)
select * from users;

-- 2. INDEX OPTIMIZATION: Creating indexes to speed up WHERE clause searches
-- Indexes dramatically reduce query time for filtered searches
create index ix_users_name on users(name);

-- Dropping index when no longer needed (to save storage and maintenance overhead)
drop index ix_users_name;

-- 3. INDEX MONITORING: Checking existing indexes on a table
-- Important for understanding current optimization state
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'users';

-- 4. OPTIMIZED SORTING: Using indexes for ORDER BY operations
-- Sorting with an index on 'name' column will be much faster
select name from users 
order by name asc;

-- 5. STATISTICS UPDATE: Keeping table statistics current for query planner
-- ANALYZE helps PostgreSQL choose optimal execution plans
analyze users;


-- 6. OPTIMIZED TABLE DESIGN: Proper data types and constraints for performance
-- Using UUID for unique identifiers, appropriate data types, and constraints
-- Primary keys and foreign keys create automatic indexes
CREATE TABLE products (
    product_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), 
    name VARCHAR(100) NOT NULL,                            
    description TEXT,                                     
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),       
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),       
    created_at TIMESTAMP DEFAULT NOW(),                     
    updated_at TIMESTAMP DEFAULT NOW()                    
);

-- Sample data for testing query performance
INSERT INTO products (name, description, price, stock)
VALUES
('Headphones', 'Noise Cancelling', 5000.00, 50),
('Headphones', 'Noise Cancelling', 6000.00, 50),
('Iphone', 'Model 14 Pro', 45000.00, 5);

-- 7. FOREIGN KEY OPTIMIZATION: Proper relationships with automatic indexing
-- Foreign keys create indexes on referencing columns for JOIN optimization
CREATE TABLE orders (
    order_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),   
    user_id UUID NOT NULL,                                
    product_id UUID NOT NULL,                              
    order_date TIMESTAMP DEFAULT NOW(),                    
    quantity INT NOT NULL CHECK (quantity > 0),           
    total_price NUMERIC(12,2) NOT NULL,                   

    -- Foreign keys automatically create indexes on referencing columns
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_orders_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Sample order insertion
insert into orders (user_id ,product_id,quantity,total_price)
values ('6be299e6-80b7-4d73-befc-7ccf9c10eaad', 'a98cd79f-c1cd-4739-8a68-f20d499f588c',1,75000.00);


-- 8. STORED PROCEDURE OPTIMIZATION: Reducing network overhead and improving performance
-- Functions can reduce multiple round-trips and encapsulate complex logic
CREATE OR REPLACE FUNCTION create_order(
    p_user_id UUID,
    p_product_id UUID,
    p_quantity INT
)
RETURNS UUID AS $$
DECLARE
    v_price NUMERIC(10,2);
    v_total NUMERIC(12,2);
    v_order_id UUID;
BEGIN
    -- Single query to get price (efficient with product_id index)
    SELECT price INTO v_price
    FROM products
    WHERE product_id = p_product_id;

    IF v_price IS NULL THEN
        RAISE EXCEPTION 'Product not found';
    END IF;

    v_total := v_price * p_quantity;

    -- Atomic operation: insert order and update stock
    INSERT INTO orders (user_id, product_id, quantity, total_price)
    VALUES (p_user_id, p_product_id, p_quantity, v_total)
    RETURNING order_id INTO v_order_id;

    -- Update stock in same transaction
    UPDATE products
    SET stock = stock - p_quantity
    WHERE product_id = p_product_id;

    RETURN v_order_id;

END;
$$ LANGUAGE plpgsql;

-- Using the optimized function
select create_order('0aede6f6-f4e1-4da5-8215-d72731fb9eba','59e7c137-dfda-4b2f-b3dd-7e080fc07d7d',1);

-- Basic query to check results
select * from orders;

-- 9. UNION ALL vs UNION: Using UNION ALL for better performance when duplicates are acceptable
-- UNION ALL is faster as it doesn't need to remove duplicates
select name, price, stock   from products where "name" = 'Headphones'
union all
select name, price, stock   from products where "name" = 'Iphone';

-- 10. EFFICIENT JOINS: Using proper JOIN syntax with indexed columns
-- INNER JOIN on foreign key columns (automatically indexed) for optimal performance
SELECT u.name, o.order_id
FROM users u  
inner JOIN orders o 
    ON u.id = o.user_id  
order by name asc; 

-- 11. INDEXED LOOKUPS: Fast single-record retrieval using primary key
-- Primary key lookups are the fastest possible queries
select * from orders where order_id = '64ac5726-3387-4df0-bfff-5b0764af54fd';

-- 12. SUBQUERY OPTIMIZATION: Correlated subquery example
-- Note: This could be optimized with window functions or JOINs for large datasets
-- Consider creating an index on orders(user_id, total_price) for better performance
SELECT u.id, u.name
FROM users u
WHERE (
    SELECT sum(total_price)
    FROM orders o
    WHERE o.user_id = u.id
) > 4000;
