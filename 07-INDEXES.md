# Indexes

An index is a data structure MySQL maintains alongside a table to make
lookups faster. Think of it like the index in the back of a book - instead
of reading every page to find a topic, you check the index and go directly
to the right page.

Without indexes, MySQL scans every row in a table to find matches. On a
table with millions of rows, that is slow. An index on the right column
makes the same query orders of magnitude faster.

## How They Work

When you create an index on a column, MySQL builds a sorted copy of that
column alongside the table. Lookups against that column then scan the small
sorted index instead of the full table.

Primary keys are indexed automatically. Foreign keys should almost always
be indexed. Everything else depends on your query patterns.

## Viewing Existing Indexes

```sql
SHOW INDEXES FROM customers;
SHOW INDEXES FROM vehicles;
SHOW INDEXES FROM sales;
```

## Creating an Index

```sql
-- Single column index
CREATE INDEX idx_vehicles_make ON vehicles(make);
CREATE INDEX idx_vehicles_status ON vehicles(status);
CREATE INDEX idx_customers_state ON customers(state);

-- Composite index (multiple columns)
CREATE INDEX idx_vehicles_make_year ON vehicles(make, year);
```

A composite index covers queries that filter on both columns together,
or just the leftmost column. An index on (make, year) helps queries
filtering on make alone, or make AND year together, but not year alone.

## EXPLAIN

EXPLAIN shows you how MySQL plans to execute a query. It tells you whether
it is using an index or doing a full table scan.

```sql
EXPLAIN SELECT * FROM vehicles WHERE make = 'Toyota';
```

Key columns in EXPLAIN output:

| Column | What it tells you |
|---|---|
| `type` | How MySQL scans the table. `ref` or `range` = index used. `ALL` = full scan. |
| `key` | Which index MySQL chose |
| `rows` | Estimated number of rows MySQL will examine |
| `Extra` | Additional info - `Using index` is good, `Using filesort` means sorting without an index |

```sql
-- Before adding an index
EXPLAIN SELECT * FROM vehicles WHERE make = 'Toyota';
-- type: ALL, rows: 75, key: NULL (full table scan)

-- Add the index
CREATE INDEX idx_vehicles_make ON vehicles(make);

-- After adding an index
EXPLAIN SELECT * FROM vehicles WHERE make = 'Toyota';
-- type: ref, rows: ~10, key: idx_vehicles_make
```

## When to Add an Index

Good candidates for indexes:
- Columns used in WHERE clauses frequently
- Columns used in JOIN ON conditions (foreign keys)
- Columns used in ORDER BY when combined with a WHERE filter
- Columns with high cardinality (many distinct values)

Poor candidates:
- Columns you rarely filter or sort on
- Columns with very low cardinality (like a boolean or a status with 3 values)
- Small tables where a full scan is already fast

## The Cost of Indexes

Indexes are not free. Every INSERT, UPDATE, and DELETE must also update
every index on the table. A table with 10 indexes on it will have slower
writes than a table with 2 indexes.

Add indexes to solve specific, measured performance problems. Do not add
them preemptively on every column.

## Dropping an Index

```sql
DROP INDEX idx_vehicles_make ON vehicles;
```

## Unique Indexes

A unique index enforces that no two rows have the same value in that column.
The `vin` column in the vehicles table already has a unique constraint, which
creates a unique index automatically.

```sql
CREATE UNIQUE INDEX idx_customers_email ON customers(email);
```

## Covering Index

A covering index includes all columns a query needs, so MySQL can answer
the query entirely from the index without touching the main table.

```sql
-- This query only needs make, model, and year
SELECT make, model, year FROM vehicles WHERE make = 'Toyota';

-- A covering index for this query
CREATE INDEX idx_vehicles_make_model_year ON vehicles(make, model, year);
```

---

Next: [Window Functions](08-WINDOW-FUNCTIONS.md)
