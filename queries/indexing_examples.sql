-- SQL Indexing Examples

-- ============================================
-- Single Column Index
-- ============================================

-- Create index on email column
CREATE INDEX idx_users_email ON users(email);

-- Query that benefits from index
EXPLAIN ANALYZE
SELECT * FROM users WHERE email = 'user@example.com';

-- ============================================
-- Composite Index
-- ============================================

-- Create composite index (order matters!)
CREATE INDEX idx_orders_user_status ON orders(user_id, status);

-- Query using leftmost prefix (uses index)
EXPLAIN ANALYZE
SELECT * FROM orders WHERE user_id = 1;

-- Query using both columns (uses index)
EXPLAIN ANALYZE
SELECT * FROM orders WHERE user_id = 1 AND status = 'completed';

-- Query using only status (does NOT use index efficiently)
EXPLAIN ANALYZE
SELECT * FROM orders WHERE status = 'completed';

-- ============================================
-- Covering Index
-- ============================================

-- Index includes all columns needed for query
CREATE INDEX idx_orders_covering ON orders(user_id, status, amount);

-- Query uses index only (no table lookup)
EXPLAIN ANALYZE
SELECT user_id, status, amount FROM orders WHERE user_id = 1;

-- ============================================
-- Partial Index
-- ============================================

-- Index only on active orders
CREATE INDEX idx_orders_active ON orders(user_id) WHERE status = 'active';

-- Query benefits from partial index
EXPLAIN ANALYZE
SELECT * FROM orders WHERE user_id = 1 AND status = 'active';

-- ============================================
-- Index on Expression
-- ============================================

-- Index on lowercased email for case-insensitive search
CREATE INDEX idx_users_email_lower ON users(LOWER(email));

-- Query uses expression index
EXPLAIN ANALYZE
SELECT * FROM users WHERE LOWER(email) = 'user@example.com';

-- ============================================
-- Index Maintenance
-- ============================================

-- Analyze table to update statistics
ANALYZE users;
ANALYZE orders;

-- Rebuild index
REINDEX INDEX idx_users_email;

-- Check index usage
SELECT 
    schemaname,
    tablename,
    indexname,
    idx_scan as index_scans,
    idx_tup_read as tuples_read,
    idx_tup_fetch as tuples_fetched
FROM pg_stat_user_indexes
WHERE tablename IN ('users', 'orders')
ORDER BY idx_scan DESC;
