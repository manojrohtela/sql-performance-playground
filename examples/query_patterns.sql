-- Common SQL Query Patterns and Optimizations

-- ============================================
-- Pattern 1: Filtering with WHERE
-- ============================================

-- BAD: Function on column prevents index usage
SELECT * FROM users WHERE UPPER(email) = 'USER@EXAMPLE.COM';

-- GOOD: Index-friendly filter
SELECT * FROM users WHERE email = 'user@example.com';

-- BETTER: If case-insensitive needed, use expression index
CREATE INDEX idx_users_email_upper ON users(UPPER(email));
SELECT * FROM users WHERE UPPER(email) = 'USER@EXAMPLE.COM';

-- ============================================
-- Pattern 2: LIMIT Optimization
-- ============================================

-- BAD: Processes all rows then limits
SELECT * FROM orders ORDER BY created_at DESC LIMIT 10;

-- GOOD: Use index on ORDER BY column
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);
SELECT * FROM orders ORDER BY created_at DESC LIMIT 10;

-- ============================================
-- Pattern 3: Aggregations
-- ============================================

-- Ensure GROUP BY columns are indexed
CREATE INDEX idx_orders_user_status ON orders(user_id, status);

-- Query benefits from index
SELECT user_id, status, COUNT(*) as count
FROM orders
GROUP BY user_id, status;

-- ============================================
-- Pattern 4: Window Functions
-- ============================================

-- Window functions can benefit from indexes
CREATE INDEX idx_orders_user_created ON orders(user_id, created_at DESC);

-- Query uses index for ordering
SELECT 
    user_id,
    amount,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY created_at DESC) as rn
FROM orders;

-- ============================================
-- Pattern 5: EXISTS vs IN vs JOIN
-- ============================================

-- EXISTS (often fastest)
SELECT u.name
FROM users u
WHERE EXISTS (
    SELECT 1 FROM orders o WHERE o.user_id = u.id AND o.status = 'completed'
);

-- IN (may be slower)
SELECT u.name
FROM users u
WHERE u.id IN (
    SELECT user_id FROM orders WHERE status = 'completed'
);

-- JOIN (good for multiple columns)
SELECT DISTINCT u.name
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE o.status = 'completed';

-- ============================================
-- Pattern 6: Avoiding SELECT *
-- ============================================

-- BAD: Fetches all columns
SELECT * FROM users WHERE id = 1;

-- GOOD: Only needed columns
SELECT id, name, email FROM users WHERE id = 1;

-- BEST: Use covering index
CREATE INDEX idx_users_covering ON users(id, name, email);
SELECT id, name, email FROM users WHERE id = 1;

-- ============================================
-- Pattern 7: Date Range Queries
-- ============================================

-- Index on date column
CREATE INDEX idx_orders_created_at ON orders(created_at);

-- Efficient range query
SELECT * FROM orders
WHERE created_at >= '2024-01-01' AND created_at < '2024-02-01';

-- ============================================
-- Pattern 8: Pagination
-- ============================================

-- OFFSET can be slow for large offsets
-- BAD: Slow for large offsets
SELECT * FROM orders ORDER BY id LIMIT 10 OFFSET 10000;

-- GOOD: Use cursor-based pagination
SELECT * FROM orders WHERE id > 10000 ORDER BY id LIMIT 10;

-- ============================================
-- Pattern 9: COUNT Optimization
-- ============================================

-- COUNT(*) is optimized
SELECT COUNT(*) FROM orders WHERE status = 'completed';

-- COUNT(column) excludes NULLs
SELECT COUNT(user_id) FROM orders;

-- For approximate counts, consider separate counter table

-- ============================================
-- Pattern 10: UNION vs UNION ALL
-- ============================================

-- UNION removes duplicates (slower)
SELECT email FROM users
UNION
SELECT email FROM admins;

-- UNION ALL keeps duplicates (faster if duplicates OK)
SELECT email FROM users
UNION ALL
SELECT email FROM admins;
