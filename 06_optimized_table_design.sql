-- 6. OPTIMIZED TABLE DESIGN: Proper data types and constraints for performance
-- Using UUID for unique identifiers, appropriate data types, and constraints
-- Primary keys and foreign keys create automatic indexes

-- Example 1: Products table with optimized design
CREATE TABLE products (
    product_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), 
    name VARCHAR(100) NOT NULL,                            
    description TEXT,                                     
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),       
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),       
    category_id INT NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),                     
    updated_at TIMESTAMP DEFAULT NOW()                    
);

-- Sample data for testing query performance
INSERT INTO products (name, description, price, stock, category_id)
VALUES
('Headphones', 'Noise Cancelling', 5000.00, 50, 1),
('Headphones Pro', 'Wireless Noise Cancelling', 6000.00, 30, 1),
('iPhone', 'Model 14 Pro', 45000.00, 5, 2),
('MacBook', 'M2 Pro', 120000.00, 3, 2);

-- Example 2: Users table with proper constraints
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    age INT CHECK (age >= 0 AND age <= 150),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Example 3: Categories table (normalized design)
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT
);

-- Insert sample categories
INSERT INTO categories (name, description) VALUES
('Electronics', 'Electronic devices and gadgets'),
('Mobile', 'Mobile phones and accessories');

-- Add foreign key constraint to products table
ALTER TABLE products 
ADD CONSTRAINT fk_products_category 
FOREIGN KEY (category_id) REFERENCES categories(id);

-- Create indexes for frequently queried columns
CREATE INDEX ix_products_category ON products(category_id);
CREATE INDEX ix_products_active ON products(is_active);
CREATE INDEX ix_products_price ON products(price);
CREATE INDEX ix_users_active ON users(is_active);
CREATE INDEX ix_users_created_at ON users(created_at);
