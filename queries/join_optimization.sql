-- SQL Join Optimization Examples

-- ============================================
-- Join Order Impact
-- ============================================

-- Join order matters for optimization
-- Smaller table first often better

-- Query 1: Users first (if users is smaller)
EXPLAIN ANALYZE
SELECT u.name, o.amount
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE u.email = 'user@example.com';

-- Query 2: Orders first (if orders is smaller)
EXPLAIN ANALYZE
SELECT u.name, o.amount
FROM orders o
JOIN users u ON o.user_id = u.id
WHERE o.status = 'completed';

-- ============================================
-- Index Usage in Joins
-- ============================================

-- Ensure foreign key is indexed
CREATE INDEX idx_orders_user_id ON orders(user_id);

-- Join uses index on foreign key
EXPLAIN ANALYZE
SELECT u.name, COUNT(o.id) as order_count
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name;

-- ============================================
-- Join Types
-- ============================================

-- INNER JOIN (most efficient)
EXPLAIN ANALYZE
SELECT u.name, o.amount
FROM users u
INNER JOIN orders o ON u.id = o.user_id;

-- LEFT JOIN (may be slower)
EXPLAIN ANALYZE
SELECT u.name, o.amount
FROM users u
LEFT JOIN orders o ON u.id = o.user_id;

-- ============================================
-- Avoiding Cartesian Products
-- ============================================

-- BAD: Missing join condition (cartesian product)
-- SELECT * FROM users, orders;

-- GOOD: Proper join condition
SELECT u.name, o.amount
FROM users u
JOIN orders o ON u.id = o.user_id;

-- ============================================
-- Subquery vs Join
-- ============================================

-- Using subquery (may be slower)
EXPLAIN ANALYZE
SELECT u.name
FROM users u
WHERE u.id IN (
    SELECT DISTINCT user_id FROM orders WHERE status = 'completed'
);

-- Using JOIN (often faster)
EXPLAIN ANALYZE
SELECT DISTINCT u.name
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE o.status = 'completed';

-- ============================================
-- Multiple Joins
-- ============================================

-- Example with multiple tables
-- Ensure all foreign keys are indexed

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255),
    price DECIMAL(10, 2)
);

CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES orders(id),
    product_id INTEGER REFERENCES products(id),
    quantity INTEGER
);

CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

-- Optimized multi-table join
EXPLAIN ANALYZE
SELECT 
    u.name,
    o.id as order_id,
    p.name as product_name,
    oi.quantity
FROM users u
JOIN orders o ON u.id = o.user_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE o.status = 'completed';
