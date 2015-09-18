# GROUP BY

GROUP BY collapses multiple rows into summary rows. Instead of seeing
every individual record, you see one row per group with aggregate
calculations applied across the group.

This is where SQL starts to feel like real data analysis.

## Basic Syntax

```sql
SELECT column, AGGREGATE_FUNCTION(other_column)
FROM table_name
GROUP BY column;
```

## Aggregate Functions

The five you will use constantly:

| Function | What it does |
|---|---|
| `COUNT(*)` | Counts rows in the group |
| `COUNT(column)` | Counts non-NULL values in a column |
| `SUM(column)` | Adds up all values |
| `AVG(column)` | Returns the average |
| `MIN(column)` | Returns the smallest value |
| `MAX(column)` | Returns the largest value |

## COUNT

```sql
-- How many vehicles does each make have?
SELECT make, COUNT(*) AS vehicle_count
FROM vehicles
GROUP BY make
ORDER BY vehicle_count DESC;

-- How many sales did each salesperson close?
SELECT salesperson_id, COUNT(*) AS sales_count
FROM sales
GROUP BY salesperson_id;
```

## SUM

```sql
-- Total revenue by year
SELECT
    YEAR(sale_date) AS year,
    SUM(sale_price) AS total_revenue
FROM sales
GROUP BY YEAR(sale_date)
ORDER BY year;

-- Total service cost per customer
SELECT
    customer_id,
    SUM(labor_cost + parts_cost) AS total_spent
FROM service_orders
GROUP BY customer_id
ORDER BY total_spent DESC;
```

## AVG, MIN, MAX

```sql
-- Average sale price by vehicle make
SELECT
    v.make,
    AVG(s.sale_price)  AS avg_sale_price,
    MIN(s.sale_price)  AS min_sale_price,
    MAX(s.sale_price)  AS max_sale_price,
    COUNT(*)           AS total_sales
FROM sales s
JOIN vehicles v ON s.vehicle_id = v.id
GROUP BY v.make
ORDER BY avg_sale_price DESC;
```

## HAVING

WHERE filters rows before grouping. HAVING filters groups after
aggregation. Use HAVING when your condition involves an aggregate function.

```sql
-- Only show makes with more than 5 vehicles
SELECT make, COUNT(*) AS vehicle_count
FROM vehicles
GROUP BY make
HAVING COUNT(*) > 5;

-- Customers who have spent over $1,000 on service
SELECT
    customer_id,
    SUM(labor_cost + parts_cost) AS total_spent
FROM service_orders
GROUP BY customer_id
HAVING SUM(labor_cost + parts_cost) > 1000
ORDER BY total_spent DESC;
```

The difference:

```sql
-- WHERE: filter before grouping (only count completed orders)
SELECT customer_id, COUNT(*) AS completed_count
FROM service_orders
WHERE status = 'completed'
GROUP BY customer_id;

-- HAVING: filter after grouping (only customers with 2+ orders)
SELECT customer_id, COUNT(*) AS order_count
FROM service_orders
GROUP BY customer_id
HAVING COUNT(*) >= 2;
```

## Grouping by Multiple Columns

```sql
-- Sales count and revenue by year and salesperson
SELECT
    YEAR(sale_date)  AS year,
    salesperson_id,
    COUNT(*)         AS sales_count,
    SUM(sale_price)  AS revenue
FROM sales
GROUP BY YEAR(sale_date), salesperson_id
ORDER BY year, revenue DESC;
```

## Practical Examples

```sql
-- Vehicle inventory summary by make and status
SELECT
    make,
    status,
    COUNT(*) AS count,
    AVG(price) AS avg_price
FROM vehicles
GROUP BY make, status
ORDER BY make, status;

-- Monthly service revenue
SELECT
    YEAR(order_date)  AS year,
    MONTH(order_date) AS month,
    COUNT(*)          AS orders,
    SUM(labor_cost)   AS labor_revenue,
    SUM(parts_cost)   AS parts_revenue,
    SUM(labor_cost + parts_cost) AS total_revenue
FROM service_orders
WHERE status = 'completed'
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY year, month;
```

---

Next: [JOINs - querying across tables](05-JOINS.md)
