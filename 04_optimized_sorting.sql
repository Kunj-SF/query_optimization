-- 4. OPTIMIZED SORTING: Using indexes for ORDER BY operations
-- Sorting with an index on 'name' column will be much faster

-- Basic sorting with index (fastest when index exists on 'name')
SELECT name FROM users 
ORDER BY name ASC;

-- Sorting in descending order
SELECT name FROM users 
ORDER BY name DESC;

-- Multi-column sorting (requires composite index for best performance)
SELECT name, email FROM users 
ORDER BY name ASC, email ASC;

-- Using LIMIT with ORDER BY (very efficient with proper indexes)
SELECT name FROM users 
ORDER BY name ASC 
LIMIT 10;

-- Pagination with OFFSET (less efficient, consider cursor-based pagination)
SELECT name FROM users 
ORDER BY name ASC 
LIMIT 10 OFFSET 20;

-- Better pagination using cursor-based approach
SELECT name FROM users 
WHERE name > 'last_name_from_previous_page'
ORDER BY name ASC 
LIMIT 10;

-- Sorting by date (make sure created_at has an index)
SELECT * FROM users 
ORDER BY created_at DESC 
LIMIT 5;
