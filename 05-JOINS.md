# JOINs

This is the section where SQL becomes genuinely powerful.

Everything before this point - SELECT, WHERE, ORDER BY, GROUP BY - operates
on a single table. JOINs let you query across multiple tables simultaneously,
combining data based on relationships between them.

The dealership database has five tables with clear relationships between them.
Customers buy vehicles. Sales connect customers to vehicles through salespersons.
Service orders track work done on vehicles for customers. A JOIN lets you pull
from all of that in a single query.

## The Concept

Tables relate to each other through keys. A foreign key in one table points
to a primary key in another.

In the dealership database:
- `sales.customer_id` references `customers.id`
- `sales.vehicle_id` references `vehicles.id`
- `sales.salesperson_id` references `salespersons.id`
- `service_orders.customer_id` references `customers.id`
- `service_orders.vehicle_id` references `vehicles.id`

A JOIN tells MySQL: "when you find a row in table A, find the matching row
in table B using this relationship, and combine them into a single result row."

## INNER JOIN

INNER JOIN returns only rows that have a match in both tables. If a row
in the left table has no match in the right table (or vice versa), it is
excluded from the results.

```sql
SELECT
    c.first_name,
    c.last_name,
    v.year,
    v.make,
    v.model,
    s.sale_date,
    s.sale_price
FROM sales s
INNER JOIN customers c ON s.customer_id = c.id
INNER JOIN vehicles  v ON s.vehicle_id  = v.id
ORDER BY s.sale_date DESC;
```

The `ON` clause defines the relationship. `s.customer_id = c.id` means:
"match each sales row to the customers row where the customer ID matches."

Notice the table aliases (`s`, `c`, `v`). When joining multiple tables you
need to tell MySQL which table each column comes from. Aliases keep this
readable. Without them you would write `sales.customer_id = customers.id`
every time.

`INNER JOIN` and `JOIN` are identical - `INNER` is optional. Most developers
just write `JOIN`.

## LEFT JOIN

LEFT JOIN returns all rows from the left table, plus matching rows from the
right table. Where there is no match, the right table columns come back as NULL.

```sql
-- All customers, with their sales if they have any
SELECT
    c.first_name,
    c.last_name,
    s.sale_date,
    s.sale_price
FROM customers c
LEFT JOIN sales s ON c.id = s.customer_id
ORDER BY c.last_name;
```

Customers who have never bought a vehicle still appear - their sale_date and
sale_price columns just show NULL.

This is the key difference from INNER JOIN. INNER JOIN would only return
customers who appear in the sales table.

## Finding Rows With No Match

LEFT JOIN is commonly used to find rows in one table that have no
corresponding rows in another.

```sql
-- Customers who have never made a purchase
SELECT
    c.first_name,
    c.last_name,
    c.email
FROM customers c
LEFT JOIN sales s ON c.id = s.customer_id
WHERE s.id IS NULL;
```

The trick: after a LEFT JOIN, rows from the left table with no match have
NULL in all right-table columns. Filtering on `WHERE right_table.id IS NULL`
isolates those unmatched rows.

```sql
-- Vehicles that have never been serviced
SELECT
    v.year,
    v.make,
    v.model,
    v.vin
FROM vehicles v
LEFT JOIN service_orders so ON v.id = so.vehicle_id
WHERE so.id IS NULL;
```

## RIGHT JOIN

RIGHT JOIN is the mirror of LEFT JOIN - returns all rows from the right table,
plus matching rows from the left. A RIGHT JOIN can always be rewritten as a
LEFT JOIN by swapping the table order.

```sql
-- Same result as the LEFT JOIN example above, written as RIGHT JOIN
SELECT
    c.first_name,
    c.last_name,
    s.sale_date
FROM sales s
RIGHT JOIN customers c ON s.customer_id = c.id;
```

Most developers stick to LEFT JOIN and adjust table order rather than using
RIGHT JOIN. It keeps queries easier to read.

## Joining More Than Two Tables

There is no limit to how many tables you can join. Add more JOIN clauses
for each additional table.

```sql
-- Full sale details: customer, vehicle, and salesperson
SELECT
    CONCAT(c.first_name, ' ', c.last_name)  AS customer,
    CONCAT(sp.first_name, ' ', sp.last_name) AS salesperson,
    v.year,
    v.make,
    v.model,
    s.sale_date,
    s.sale_price
FROM sales s
JOIN customers    c  ON s.customer_id    = c.id
JOIN vehicles     v  ON s.vehicle_id     = v.id
JOIN salespersons sp ON s.salesperson_id = sp.id
ORDER BY s.sale_date DESC;
```

```sql
-- Service history with customer and vehicle details
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer,
    v.year,
    v.make,
    v.model,
    so.order_date,
    so.description,
    so.labor_cost + so.parts_cost AS total_cost,
    so.status
FROM service_orders so
JOIN customers c ON so.customer_id = c.id
JOIN vehicles  v ON so.vehicle_id  = v.id
ORDER BY so.order_date DESC;
```

## Joining Aggregates

JOINs and GROUP BY work together naturally.

```sql
-- Total revenue and deal count per salesperson
SELECT
    CONCAT(sp.first_name, ' ', sp.last_name) AS salesperson,
    sp.location,
    COUNT(s.id)        AS deals_closed,
    SUM(s.sale_price)  AS total_revenue,
    AVG(s.sale_price)  AS avg_deal_size
FROM salespersons sp
LEFT JOIN sales s ON sp.id = s.salesperson_id
GROUP BY sp.id, sp.first_name, sp.last_name, sp.location
ORDER BY total_revenue DESC;
```

Using LEFT JOIN here ensures salespersons with zero sales still appear
in the results.

```sql
-- Customers ranked by total service spend
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer,
    c.city,
    COUNT(so.id)                           AS service_visits,
    SUM(so.labor_cost + so.parts_cost)     AS total_spent
FROM customers c
JOIN service_orders so ON c.id = so.customer_id
GROUP BY c.id, c.first_name, c.last_name, c.city
HAVING total_spent > 200
ORDER BY total_spent DESC;
```

## Self Join

A self join joins a table to itself. Useful when rows in a table reference
other rows in the same table.

The salespersons table has a `manager_id` column that references another
row in the same table. James and Maria are managers (manager_id is NULL),
and the other six salespersons each report to one of them.

```sql
-- Each salesperson alongside their manager's name
SELECT
    CONCAT(s.first_name, ' ', s.last_name) AS salesperson,
    s.location,
    CONCAT(m.first_name, ' ', m.last_name) AS manager
FROM salespersons s
LEFT JOIN salespersons m ON s.manager_id = m.id
ORDER BY m.last_name, s.last_name;
```

Using LEFT JOIN ensures managers themselves (who have no manager_id) still
appear in the results with NULL in the manager column. INNER JOIN would
exclude them.

You need two aliases for the same table - `s` for the salesperson row and
`m` for the manager row - to tell MySQL which instance you mean on each
side of the join.

## JOIN vs Subquery

Anything you can do with a subquery in the FROM clause you can usually do
with a JOIN instead. JOINs tend to be faster and are often easier to read.

```sql
-- Using a subquery (works, but slower)
SELECT c.first_name, c.last_name, sub.total_sales
FROM customers c
JOIN (
    SELECT customer_id, COUNT(*) AS total_sales
    FROM sales
    GROUP BY customer_id
) sub ON c.id = sub.customer_id;

-- Using GROUP BY with JOIN (preferred)
SELECT
    c.first_name,
    c.last_name,
    COUNT(s.id) AS total_sales
FROM customers c
JOIN sales s ON c.id = s.customer_id
GROUP BY c.id, c.first_name, c.last_name;
```

---

Next: [Subqueries](06-SUBQUERIES.md)
