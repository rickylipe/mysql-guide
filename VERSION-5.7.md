# MySQL 5.7

*Released October 2015. General availability.*

MySQL 5.7 introduced several features worth knowing. The biggest additions
for everyday query writing are JSON support and generated columns.

---

## JSON Data Type

5.7 added a native JSON data type and a set of functions for working with
JSON values stored in columns.

### Storing JSON

```sql
-- Add a JSON column to an existing table
ALTER TABLE vehicles ADD COLUMN features JSON;

-- Insert a row with JSON data
UPDATE vehicles
SET features = '{"sunroof": true, "navigation": true, "seats": 5}'
WHERE id = 41;
```

### Extracting Values

The `->` operator (shorthand for `JSON_EXTRACT`) pulls a value out of a
JSON column by path.

```sql
-- Extract a single value
SELECT
    make,
    model,
    features->'$.sunroof'     AS has_sunroof,
    features->'$.seats'       AS seat_count
FROM vehicles
WHERE features IS NOT NULL;
```

The `->>` operator extracts and unquotes the value (returns a plain string
instead of a JSON string).

```sql
SELECT
    make,
    model,
    features->>'$.navigation' AS navigation
FROM vehicles
WHERE features->>'$.navigation' = 'true';
```

### JSON Functions

```sql
-- Check if a key exists
SELECT make, model
FROM vehicles
WHERE JSON_CONTAINS_PATH(features, 'one', '$.sunroof');

-- Get all keys in a JSON object
SELECT JSON_KEYS(features) FROM vehicles WHERE id = 41;

-- Update a single key without replacing the whole object
UPDATE vehicles
SET features = JSON_SET(features, '$.color_options', JSON_ARRAY('red', 'white', 'blue'))
WHERE id = 41;

-- Get the length of a JSON array
SELECT JSON_LENGTH(features, '$.color_options') FROM vehicles WHERE id = 41;
```

### Indexing JSON Values

You cannot index a JSON column directly, but you can index a generated
column that extracts a specific value from it (see Generated Columns below).

---

## Generated Columns

Generated columns compute their value automatically from an expression.
They come in two types: virtual (computed on the fly) and stored (computed
and saved to disk).

```sql
-- Add a virtual generated column for total service cost
ALTER TABLE service_orders
ADD COLUMN total_cost DECIMAL(8,2)
    GENERATED ALWAYS AS (labor_cost + parts_cost) VIRTUAL;

-- Now you can query it directly
SELECT id, description, total_cost
FROM service_orders
ORDER BY total_cost DESC;
```

Stored generated columns can be indexed, which is how you index JSON values:

```sql
-- Add a stored generated column that extracts a JSON value
ALTER TABLE vehicles
ADD COLUMN has_sunroof TINYINT(1)
    GENERATED ALWAYS AS (features->'$.sunroof') STORED;

-- Index it
CREATE INDEX idx_vehicles_sunroof ON vehicles(has_sunroof);

-- Now this query uses the index
SELECT make, model FROM vehicles WHERE has_sunroof = 1;
```

---

## Fractional Seconds

5.7 improved support for sub-second precision in datetime columns.
The precision (0-6) specifies how many decimal places to store.

```sql
-- Column with microsecond precision
ALTER TABLE service_orders
ADD COLUMN completed_at DATETIME(6);

-- NOW(6) returns current time with microsecond precision
UPDATE service_orders
SET completed_at = NOW(6)
WHERE id = 1;
```

---

## Improved EXPLAIN

5.7 added `EXPLAIN FORMAT=JSON` which provides much more detail than the
traditional tabular output, including cost estimates and actual row counts.

```sql
EXPLAIN FORMAT=JSON
SELECT c.first_name, COUNT(s.id)
FROM customers c
LEFT JOIN sales s ON c.id = s.customer_id
GROUP BY c.id;
```

Also added in 5.7: `EXPLAIN ANALYZE` (shows actual execution statistics,
not just estimates).

---

## sys Schema

5.7 introduced the `sys` schema - a set of views and stored procedures
built on top of Performance Schema that make it much easier to diagnose
performance problems.

```sql
-- Top 10 queries by total execution time
SELECT * FROM sys.statement_analysis LIMIT 10;

-- Tables with no indexes
SELECT * FROM sys.schema_tables_with_full_table_scans;

-- Current connections and what they are doing
SELECT * FROM sys.processlist;
```

---

## CHANGELOG Update

See [CHANGELOG.md](CHANGELOG.md) for the full version history.
