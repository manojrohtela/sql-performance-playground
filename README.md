# SQL Performance Playground

SQL query tuning playground with indexing examples, join optimizations, EXPLAIN plans, and performance patterns.

## Contents

- [Queries](./queries/) - Sample queries demonstrating optimization techniques
- [Notes](./notes/) - Documentation on SQL performance concepts
- [Examples](./examples/) - Real-world optimization examples

## Topics Covered

### Indexing
- Single column indexes
- Composite indexes
- Covering indexes
- Partial indexes
- Index selection strategies

### Join Optimization
- Inner joins vs outer joins
- Join order optimization
- Index usage in joins
- Nested loop vs hash joins

### EXPLAIN Plans
- Reading EXPLAIN output
- Identifying bottlenecks
- Query plan optimization
- Index usage analysis

### Query Patterns
- Subquery optimization
- Window functions
- Aggregations
- Filtering strategies

## Quick Start

### Setup Sample Database

```sql
-- Create sample tables
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    name VARCHAR(255),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    amount DECIMAL(10, 2),
    status VARCHAR(50),
    created_at TIMESTAMP DEFAULT NOW()
);

-- Add sample data
INSERT INTO users (email, name) VALUES 
    ('user1@example.com', 'User One'),
    ('user2@example.com', 'User Two');

INSERT INTO orders (user_id, amount, status) VALUES
    (1, 100.00, 'completed'),
    (1, 200.00, 'pending'),
    (2, 150.00, 'completed');
```

### Analyze Query Performance

```sql
-- Use EXPLAIN to analyze query
EXPLAIN ANALYZE
SELECT u.name, SUM(o.amount) as total
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE o.status = 'completed'
GROUP BY u.id, u.name;
```

## Indexing Examples

See [queries/indexing_examples.sql](./queries/indexing_examples.sql) for:
- Creating indexes
- Analyzing index usage
- Composite index examples
- Covering index patterns

## Join Optimization

See [queries/join_optimization.sql](./queries/join_optimization.sql) for:
- Join order impact
- Index usage in joins
- Join type selection
- Performance comparisons

## Common Pitfalls

1. **Missing Indexes**: Queries doing full table scans
2. **Wrong Index Order**: Composite indexes with wrong column order
3. **Over-Indexing**: Too many indexes slowing down writes
4. **Inefficient Joins**: Cartesian products, wrong join types
5. **Subquery Issues**: Correlated subqueries that could be joins

## Best Practices

1. Always use EXPLAIN ANALYZE for production queries
2. Index foreign keys
3. Index frequently filtered columns
4. Use composite indexes for multi-column queries
5. Monitor slow query logs
6. Regular index maintenance
7. Consider covering indexes for hot queries
8. Balance read and write performance

## License

MIT License
