# ORDER BY

ORDER BY controls the sort order of your results. Without it, MySQL
returns rows in whatever order it finds them - which is not guaranteed
to be consistent between queries.

## Basic Syntax

```sql
SELECT column1, column2
FROM table_name
ORDER BY column1;
```

Default sort order is ascending (A to Z, lowest to highest, oldest to newest).

## ASC and DESC

```sql
-- Ascending (default) - low to high
SELECT year, make, model, price
FROM vehicles
ORDER BY price ASC;

-- Descending - high to low
SELECT year, make, model, price
FROM vehicles
ORDER BY price DESC;
```

## Multiple Columns

Sort by more than one column. MySQL sorts by the first column, then
breaks ties using the second, and so on.

```sql
SELECT year, make, model, price
FROM vehicles
ORDER BY make ASC, year DESC;
```

This sorts by make alphabetically, and within each make, shows newest
vehicles first.

## Sorting by Column Position

You can reference columns by their position in the SELECT list instead
of by name. Position 1 is the first column selected.

```sql
SELECT year, make, model, price
FROM vehicles
ORDER BY 4 DESC;  -- sorts by price
```

This works but is fragile - if you change the SELECT list the sort
column shifts silently. Name your columns explicitly when the query
will be maintained long-term.

## Sorting Expressions

You can sort by calculated values.

```sql
SELECT
    id,
    labor_cost,
    parts_cost,
    labor_cost + parts_cost AS total
FROM service_orders
ORDER BY labor_cost + parts_cost DESC;
```

## Sorting with NULL

NULL values sort **first** in ascending order and **last** in descending
order by default in MySQL.

```sql
-- NULL trims appear first in ASC order
SELECT year, make, model, trim
FROM vehicles
ORDER BY trim ASC;

-- NULL trims appear last in DESC order
SELECT year, make, model, trim
FROM vehicles
ORDER BY trim DESC;
```

To push NULLs to the end of an ascending sort:

```sql
-- Force NULLs to sort last in ASC order
SELECT year, make, model, trim
FROM vehicles
ORDER BY trim IS NULL ASC, trim ASC;
```

`trim IS NULL` evaluates to 0 for non-NULL rows and 1 for NULL rows.
Sorting that expression ASC puts non-NULL rows (0) first, NULL rows (1) last.

## Combined with WHERE and LIMIT

```sql
-- Top 10 most expensive available vehicles
SELECT year, make, model, price
FROM vehicles
WHERE status = 'available'
ORDER BY price DESC
LIMIT 10;

-- Most recent service orders
SELECT id, order_date, description, labor_cost + parts_cost AS total
FROM service_orders
ORDER BY order_date DESC
LIMIT 20;
```

---

Next: [GROUP BY - aggregating data](04-GROUP-BY.md)
