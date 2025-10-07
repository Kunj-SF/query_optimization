-- 1. QUERY ANALYSIS: Using EXPLAIN ANALYZE to understand query performance
-- This shows the actual execution plan and timing for optimization analysis

-- Basic EXPLAIN ANALYZE to see execution plan and actual performance
EXPLAIN ANALYZE SELECT * FROM users WHERE name = 'kana';

-- JSON format provides more detailed execution information
EXPLAIN ANALYZE (FORMAT JSON) SELECT * FROM users WHERE name = 'kana';

-- Basic select query (can be slow without proper indexing)
SELECT * FROM users;

-- Additional EXPLAIN options for more detailed analysis
EXPLAIN (ANALYZE, BUFFERS, VERBOSE) SELECT * FROM users WHERE name = 'kana';

-- Understanding query costs without execution
EXPLAIN SELECT * FROM users WHERE name = 'kana';
