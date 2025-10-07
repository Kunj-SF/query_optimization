-- 5. STATISTICS UPDATE: Keeping table statistics current for query planner
-- ANALYZE helps PostgreSQL choose optimal execution plans

-- Update statistics for a specific table
ANALYZE users;

-- Update statistics for all tables in the database
ANALYZE;

-- Update statistics for specific columns only
ANALYZE users (name, email);

-- Check when statistics were last updated
SELECT 
    schemaname,
    tablename,
    last_analyze,
    last_autoanalyze,
    n_tup_ins as inserts,
    n_tup_upd as updates,
    n_tup_del as deletes
FROM pg_stat_user_tables 
WHERE tablename = 'users';

-- View current statistics for a table
SELECT 
    attname as column_name,
    n_distinct,
    most_common_vals,
    most_common_freqs
FROM pg_stats 
WHERE tablename = 'users';

-- Set automatic statistics collection (usually done at database level)
-- ALTER TABLE users SET (autovacuum_analyze_threshold = 100);
-- ALTER TABLE users SET (autovacuum_analyze_scale_factor = 0.1);

-- Force statistics update after bulk operations
-- Example: After large INSERT/UPDATE/DELETE operations
-- ANALYZE users;
