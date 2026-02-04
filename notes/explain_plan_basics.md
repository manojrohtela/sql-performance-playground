# EXPLAIN Plan Basics

## Overview

EXPLAIN and EXPLAIN ANALYZE are tools to understand how PostgreSQL executes queries and identify performance bottlenecks.

## EXPLAIN vs EXPLAIN ANALYZE

- **EXPLAIN**: Shows query plan without executing
- **EXPLAIN ANALYZE**: Executes query and shows actual performance

## Reading EXPLAIN Output

### Key Columns

- **Node Type**: Operation type (Seq Scan, Index Scan, Hash Join, etc.)
- **Cost**: Estimated cost (startup cost .. total cost)
- **Rows**: Estimated number of rows
- **Width**: Average row width in bytes
- **Actual Time**: Actual execution time (EXPLAIN ANALYZE only)
- **Actual Rows**: Actual rows returned (EXPLAIN ANALYZE only)

### Common Node Types

#### Seq Scan (Sequential Scan)
- Full table scan
- Usually slow for large tables
- Look for: Missing index

#### Index Scan
- Uses index to find rows
- Good performance
- Look for: Proper index usage

#### Index Only Scan
- Uses index only, no table access
- Best performance
- Look for: Covering index

#### Bitmap Index Scan + Bitmap Heap Scan
- Uses bitmap to collect row locations
- Then fetches rows from table
- Good for multiple conditions

#### Nested Loop
- For each row in outer table, scan inner table
- Good for small tables
- Bad for large tables

#### Hash Join
- Builds hash table from smaller table
- Probes hash table for matches
- Good for larger tables

#### Merge Join
- Sorts both tables
- Merges sorted results
- Good when data already sorted

## Example Analysis

```sql
EXPLAIN ANALYZE
SELECT u.name, o.amount
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE u.email = 'user@example.com';
```

### Good Plan:
```
Nested Loop  (cost=0.29..8.45 rows=1 width=64)
  ->  Index Scan using idx_users_email on users u
        (cost=0.29..4.30 rows=1 width=36)
  ->  Index Scan using idx_orders_user_id on orders o
        (cost=0.00..4.15 rows=1 width=28)
```

### Bad Plan:
```
Hash Join  (cost=22.50..45.00 rows=1 width=64)
  Hash Cond: (o.user_id = u.id)
  ->  Seq Scan on orders o  (cost=0.00..22.50 rows=1000)
  ->  Hash  (cost=22.50..22.50 rows=1)
        ->  Seq Scan on users u  (cost=0.00..22.50 rows=1)
```

## Optimization Tips

1. **Look for Seq Scan**: Usually indicates missing index
2. **Check Row Estimates**: Large differences indicate outdated statistics
3. **Analyze Join Types**: Nested loops for small tables, hash for large
4. **Index Usage**: Ensure indexes are being used
5. **Cost Comparison**: Lower cost is better

## Common Issues

### Missing Index
- **Symptom**: Seq Scan on large table
- **Solution**: Add appropriate index

### Outdated Statistics
- **Symptom**: Large difference between estimated and actual rows
- **Solution**: Run ANALYZE

### Wrong Join Type
- **Symptom**: Nested loop on large tables
- **Solution**: Ensure proper indexes, consider query rewrite

### Suboptimal Index
- **Symptom**: Index scan but still slow
- **Solution**: Check index selectivity, consider composite index

## Best Practices

1. Always use EXPLAIN ANALYZE for production queries
2. Compare plans before and after optimization
3. Run ANALYZE regularly to update statistics
4. Monitor slow query logs
5. Test with realistic data volumes
