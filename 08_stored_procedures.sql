-- 8. STORED PROCEDURE OPTIMIZATION: Reducing network overhead and improving performance
-- Functions can reduce multiple round-trips and encapsulate complex logic

-- Function to create an order with all business logic in one transaction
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
    v_current_stock INT;
BEGIN
    -- Single query to get price and stock (efficient with product_id index)
    SELECT price, stock INTO v_price, v_current_stock
    FROM products
    WHERE product_id = p_product_id AND is_active = true;

    IF v_price IS NULL THEN
        RAISE EXCEPTION 'Product not found or inactive';
    END IF;

    IF v_current_stock < p_quantity THEN
        RAISE EXCEPTION 'Insufficient stock. Available: %, Requested: %', v_current_stock, p_quantity;
    END IF;

    v_total := v_price * p_quantity;

    -- Atomic operation: insert order and update stock
    INSERT INTO orders (user_id, product_id, quantity, total_price)
    VALUES (p_user_id, p_product_id, p_quantity, v_total)
    RETURNING order_id INTO v_order_id;

    -- Update stock in same transaction
    UPDATE products
    SET stock = stock - p_quantity,
        updated_at = NOW()
    WHERE product_id = p_product_id;

    RETURN v_order_id;

EXCEPTION
    WHEN OTHERS THEN
        -- Log error and re-raise
        RAISE NOTICE 'Error in create_order: %', SQLERRM;
        RAISE;
END;
$$ LANGUAGE plpgsql;

-- Function to get user order summary
CREATE OR REPLACE FUNCTION get_user_order_summary(p_user_id UUID)
RETURNS TABLE(
    total_orders INT,
    total_spent NUMERIC(12,2),
    avg_order_value NUMERIC(12,2),
    last_order_date TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        COUNT(*)::INT as total_orders,
        COALESCE(SUM(o.total_price), 0) as total_spent,
        COALESCE(AVG(o.total_price), 0) as avg_order_value,
        MAX(o.order_date) as last_order_date
    FROM orders o
    WHERE o.user_id = p_user_id;
END;
$$ LANGUAGE plpgsql;

-- Function to update product stock
CREATE OR REPLACE FUNCTION update_product_stock(
    p_product_id UUID,
    p_quantity_change INT
)
RETURNS BOOLEAN AS $$
DECLARE
    v_new_stock INT;
BEGIN
    UPDATE products 
    SET stock = stock + p_quantity_change,
        updated_at = NOW()
    WHERE product_id = p_product_id
    RETURNING stock INTO v_new_stock;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product not found';
    END IF;

    IF v_new_stock < 0 THEN
        RAISE EXCEPTION 'Stock cannot be negative. Current stock would be: %', v_new_stock;
    END IF;

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Using the optimized functions
SELECT create_order('0aede6f6-f4e1-4da5-8215-d72731fb9eba','59e7c137-dfda-4b2f-b3dd-7e080fc07d7d', 1);

-- Get user summary
SELECT * FROM get_user_order_summary('0aede6f6-f4e1-4da5-8215-d72731fb9eba');

-- Basic query to check results
SELECT * FROM orders ORDER BY order_date DESC LIMIT 5;
