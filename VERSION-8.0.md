# MySQL 8.0

*Released April 2018. General availability.*

MySQL 8.0 is the most significant release since 5.0. The headline additions
for query writing are window functions and CTEs (Common Table Expressions),
which bring MySQL in line with what PostgreSQL and SQL Server have had for years.

---

## Window Functions

Window functions perform calculations across a set of rows related to the
current row without collapsing them into groups. Unlike GROUP BY aggregates,
every row keeps its own identity while also getting a calculated value based
on a defined window of surrounding rows.

See [08-WINDOW-FUNCTIONS.md](08-WINDOW-FUNCTIONS.md) for the full reference.

Quick example:

```sql
-- Rank each sale by price
SELECT
    id,
    sale_date,
    sale_price,
    RANK() OVER (ORDER BY sale_price DESC) AS price_rank
FROM sales
ORDER BY price_rank;
```

---

## CTEs (Common Table Expressions)

CTEs let you name a subquery and reference it like a table, making complex
queries dramatically easier to read and maintain.

See [09-CTES.md](09-CTES.md) for the full reference.

Quick example:

```sql
WITH high_value_customers AS (
    SELECT customer_id, SUM(sale_price) AS total_spent
    FROM sales
    GROUP BY customer_id
    HAVING SUM(sale_price) > 25000
)
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer,
    hvc.total_spent
FROM customers c
JOIN high_value_customers hvc ON c.id = hvc.customer_id
ORDER BY hvc.total_spent DESC;
```

---

## Roles and Privilege Management

8.0 introduced roles - named collections of privileges that can be granted
to users as a unit.

```sql
-- Create a role
CREATE ROLE read_only;

-- Grant privileges to the role
GRANT SELECT ON dealership.* TO read_only;

-- Assign the role to a user
GRANT read_only TO 'reporting_user'@'localhost';

-- Activate the role for the session
SET ROLE read_only;
```

---

## Invisible Indexes

Indexes can be marked invisible so the optimizer ignores them without
dropping them. Useful for testing whether an index is actually being used
before committing to removing it.

```sql
-- Make an index invisible
ALTER TABLE vehicles ALTER INDEX idx_vehicles_make INVISIBLE;

-- Confirm the optimizer ignores it
EXPLAIN SELECT * FROM vehicles WHERE make = 'Toyota';

-- Make it visible again
ALTER TABLE vehicles ALTER INDEX idx_vehicles_make VISIBLE;
```

---

## Descending Indexes

5.x only supported ascending indexes. 8.0 added true descending indexes,
which can improve performance on queries that sort DESC.

```sql
CREATE INDEX idx_sales_date_desc ON sales(sale_date DESC);
```

---

## Improved JSON

8.0 added more JSON functions on top of what 5.7 introduced:

```sql
-- Pretty-print JSON
SELECT JSON_PRETTY(features) FROM vehicles WHERE id = 41;

-- Merge two JSON objects
SELECT JSON_MERGE_PATCH(
    '{"sunroof": true}',
    '{"navigation": false}'
);

-- Return overlapping values between two JSON arrays
SELECT JSON_OVERLAPS('[1, 2, 3]', '[3, 4, 5]');
```

---

## Default Character Set Change

8.0 changed the default character set from `latin1` to `utf8mb4` and
the default collation from `latin1_swedish_ci` to `utf8mb4_0900_ai_ci`.

If you are migrating from 5.x to 8.0, check your character set and
collation settings before upgrading to avoid unexpected sorting behavior
or data conversion issues.

---

## CHANGELOG Update

See [CHANGELOG.md](CHANGELOG.md) for the full version history.
