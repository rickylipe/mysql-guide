# Subqueries

A subquery is a query nested inside another query. The inner query runs
first, and its result is used by the outer query.

They are useful when you need to filter, calculate, or compare against
a result that you cannot get from the base table directly.

## Subquery in WHERE

The most common use: compare a value against the result of another query.

```sql
-- Vehicles priced above the average price
SELECT year, make, model, price
FROM vehicles
WHERE price > (SELECT AVG(price) FROM vehicles);
```

The inner query `SELECT AVG(price) FROM vehicles` runs first and returns
a single number. The outer query then uses that number in its WHERE clause.

```sql
-- Customers who have made at least one purchase
SELECT first_name, last_name, email
FROM customers
WHERE id IN (SELECT DISTINCT customer_id FROM sales);

-- Customers who have never made a purchase
SELECT first_name, last_name, email
FROM customers
WHERE id NOT IN (SELECT DISTINCT customer_id FROM sales);
```

## Subquery in FROM

A subquery in the FROM clause creates a temporary table (called a derived
table) that the outer query treats like a real table.

```sql
-- Average number of service visits per customer
SELECT AVG(visit_count) AS avg_visits
FROM (
    SELECT customer_id, COUNT(*) AS visit_count
    FROM service_orders
    GROUP BY customer_id
) AS customer_visits;
```

The inner query produces a table with customer_id and visit_count. The
outer query averages the visit_count across that derived table.

Derived tables must have an alias - the `AS customer_visits` part is required.

```sql
-- Top 5 customers by service revenue, with their names
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer,
    revenue_data.total_spent
FROM customers c
JOIN (
    SELECT
        customer_id,
        SUM(labor_cost + parts_cost) AS total_spent
    FROM service_orders
    GROUP BY customer_id
) AS revenue_data ON c.id = revenue_data.customer_id
ORDER BY revenue_data.total_spent DESC
LIMIT 5;
```

## Subquery in SELECT

A subquery in the SELECT clause runs once for every row in the outer query.
Use sparingly - this can be slow on large tables.

```sql
-- Each vehicle with the count of service orders it has had
SELECT
    v.year,
    v.make,
    v.model,
    (SELECT COUNT(*) FROM service_orders so WHERE so.vehicle_id = v.id) AS service_count
FROM vehicles v
ORDER BY service_count DESC;
```

This works but a LEFT JOIN with GROUP BY is usually faster:

```sql
SELECT
    v.year,
    v.make,
    v.model,
    COUNT(so.id) AS service_count
FROM vehicles v
LEFT JOIN service_orders so ON v.id = so.vehicle_id
GROUP BY v.id, v.year, v.make, v.model
ORDER BY service_count DESC;
```

## Correlated Subquery

A correlated subquery references columns from the outer query. It runs
once per row of the outer query, using values from that row.

```sql
-- Vehicles with a price above the average for their make
SELECT year, make, model, price
FROM vehicles v1
WHERE price > (
    SELECT AVG(price)
    FROM vehicles v2
    WHERE v2.make = v1.make
);
```

For each vehicle (v1), the subquery calculates the average price for
vehicles of the same make (v2.make = v1.make) and compares. Correlated
subqueries can be slow - consider a JOIN with a derived table if performance
is a concern.

## EXISTS and NOT EXISTS

EXISTS returns true if the subquery returns any rows at all. It stops
as soon as it finds the first match, which makes it faster than IN for
large datasets.

```sql
-- Customers who have both bought a vehicle AND had service done
SELECT first_name, last_name
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM sales WHERE customer_id = c.id
)
AND EXISTS (
    SELECT 1 FROM service_orders WHERE customer_id = c.id
);
```

```sql
-- Vehicles currently in service that have never been sold
SELECT year, make, model, vin
FROM vehicles v
WHERE status = 'service'
AND NOT EXISTS (
    SELECT 1 FROM sales WHERE vehicle_id = v.id
);
```

`SELECT 1` is conventional inside EXISTS - you are only checking whether
any rows exist, not retrieving data, so returning 1 is efficient.

---

Next: [Indexes](07-INDEXES.md)
