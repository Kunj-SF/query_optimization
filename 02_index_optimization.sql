-- 2. INDEX OPTIMIZATION: Creating indexes to speed up WHERE clause searches
-- Indexes dramatically reduce query time for filtered searches

-- Creating a single-column index
CREATE INDEX ix_users_name ON users(name);

-- Creating a multi-column index (useful for queries with multiple WHERE conditions)
CREATE INDEX ix_users_name_email ON users(name, email);

-- Creating a partial index (only indexes rows that meet a condition)
CREATE INDEX ix_users_active ON users(name) WHERE active = true;

-- Creating a unique index (ensures uniqueness while providing performance)
CREATE UNIQUE INDEX ix_users_email_unique ON users(email);

-- Dropping index when no longer needed (to save storage and maintenance overhead)
DROP INDEX ix_users_name;

-- Creating index concurrently (doesn't block table writes during creation)
CREATE INDEX CONCURRENTLY ix_users_created_at ON users(created_at);

-- Checking index usage statistics
SELECT 
    schemaname,
    tablename,
    indexname,
    idx_scan as index_scans,
    idx_tup_read as tuples_read,
    idx_tup_fetch as tuples_fetched
FROM pg_stat_user_indexes 
WHERE tablename = 'users'
ORDER BY idx_scan DESC;
