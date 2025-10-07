-- 7. FOREIGN KEY OPTIMIZATION: Proper relationships with automatic indexing
-- Foreign keys create indexes on referencing columns for JOIN optimization

-- Create orders table with foreign key relationships
CREATE TABLE orders (
    order_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),   
    user_id UUID NOT NULL,                                
    product_id UUID NOT NULL,                              
    order_date TIMESTAMP DEFAULT NOW(),                    
    quantity INT NOT NULL CHECK (quantity > 0),           
    total_price NUMERIC(12,2) NOT NULL,                   
    status VARCHAR(20) DEFAULT 'pending',

    -- Foreign keys automatically create indexes on referencing columns
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_orders_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Sample order insertion
INSERT INTO orders (user_id, product_id, quantity, total_price)
VALUES 
('6be299e6-80b7-4d73-befc-7ccf9c10eaad', 'a98cd79f-c1cd-4739-8a68-f20d499f588c', 1, 75000.00);

-- Additional indexes for common query patterns
CREATE INDEX ix_orders_user_date ON orders(user_id, order_date);
CREATE INDEX ix_orders_status ON orders(status);
CREATE INDEX ix_orders_date ON orders(order_date);

-- Example: Order details table with multiple foreign keys
CREATE TABLE order_details (
    id SERIAL PRIMARY KEY,
    order_id UUID NOT NULL,
    product_id UUID NOT NULL,
    quantity INT NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    
    CONSTRAINT fk_order_details_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_order_details_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Composite index for order details queries
CREATE INDEX ix_order_details_order_product ON order_details(order_id, product_id);

-- Check foreign key constraints
SELECT 
    tc.table_name, 
    tc.constraint_name, 
    tc.constraint_type, 
    kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM 
    information_schema.table_constraints AS tc 
    JOIN information_schema.key_column_usage AS kcu
      ON tc.constraint_name = kcu.constraint_name
      AND tc.table_schema = kcu.table_schema
    JOIN information_schema.constraint_column_usage AS ccu
      ON ccu.constraint_name = tc.constraint_name
      AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY' 
    AND tc.table_name IN ('orders', 'order_details');
