-- 3. INDEX MONITORING: Checking existing indexes on a table
-- Important for understanding current optimization state

-- View all indexes for a specific table
SELECT 
    indexname, 
    indexdef
FROM pg_indexes
WHERE tablename = 'users';

-- More detailed index information
SELECT 
    t.relname AS table_name,
    i.relname AS index_name,
    a.attname AS column_name,
    ix.indisunique AS is_unique,
    ix.indisprimary AS is_primary
FROM 
    pg_class t,
    pg_class i,
    pg_index ix,
    pg_attribute a
WHERE 
    t.oid = ix.indrelid
    AND i.oid = ix.indexrelid
    AND a.attrelid = t.oid
    AND a.attnum = ANY(ix.indkey)
    AND t.relkind = 'r'
    AND t.relname = 'users'
ORDER BY t.relname, i.relname;

-- Check index sizes
SELECT 
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexname::regclass)) AS index_size
FROM pg_indexes 
WHERE tablename = 'users';

-- Find unused indexes (be careful before dropping)
SELECT 
    schemaname,
    tablename,
    indexname,
    idx_scan,
    pg_size_pretty(pg_relation_size(indexname::regclass)) AS index_size
FROM pg_stat_user_indexes 
WHERE idx_scan = 0 
    AND tablename = 'users';
