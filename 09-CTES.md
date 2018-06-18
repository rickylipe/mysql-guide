# CTEs - Common Table Expressions

A CTE (Common Table Expression) is a named temporary result set that you
define at the top of a query and reference like a table in the query below.

Think of it as giving a subquery a name and moving it out of the middle
of your SQL so the query reads top to bottom instead of inside out.

**Requires MySQL 8.0+**

## Basic Syntax

```sql
WITH cte_name AS (
    SELECT ...
)
SELECT *
FROM cte_name;
```

## Readability

The most immediate benefit of CTEs is readable code. Compare these two
equivalent queries:

Without CTE:
```sql
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer,
    sub.total_spent
FROM customers c
JOIN (
    SELECT customer_id, SUM(labor_cost + parts_cost) AS total_spent
    FROM service_orders
    WHERE status = 'completed'
    GROUP BY customer_id
) sub ON c.id = sub.customer_id
WHERE sub.total_spent > 500
ORDER BY sub.total_spent DESC;
```

With CTE:
```sql
WITH customer_service_spend AS (
    SELECT
        customer_id,
        SUM(labor_cost + parts_cost) AS total_spent
    FROM service_orders
    WHERE status = 'completed'
    GROUP BY customer_id
)
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer,
    css.total_spent
FROM customers c
JOIN customer_service_spend css ON c.id = css.customer_id
WHERE css.total_spent > 500
ORDER BY css.total_spent DESC;
```

Same result. The CTE version reads like a sentence: first define what
customer_service_spend means, then use it.

## Multiple CTEs

Chain multiple CTEs together. Each one can reference CTEs defined above it.

```sql
WITH
-- Step 1: total revenue per salesperson
salesperson_revenue AS (
    SELECT
        salesperson_id,
        COUNT(*)        AS deals,
        SUM(sale_price) AS revenue
    FROM sales
    GROUP BY salesperson_id
),
-- Step 2: join salesperson names
salesperson_summary AS (
    SELECT
        CONCAT(sp.first_name, ' ', sp.last_name) AS name,
        sp.location,
        sr.deals,
        sr.revenue
    FROM salespersons sp
    JOIN salesperson_revenue sr ON sp.id = sr.salesperson_id
)
-- Final query
SELECT
    name,
    location,
    deals,
    revenue,
    ROUND(revenue / deals, 2) AS avg_deal_size
FROM salesperson_summary
ORDER BY revenue DESC;
```

## CTEs vs Subqueries

CTEs and subqueries are equivalent in most cases. Use whichever makes
the query easier to read and maintain.

CTEs are better when:
- You reference the same subquery more than once
- The subquery is complex enough to deserve a name
- You want the query to read sequentially

Subqueries are fine when:
- The logic is simple and self-explanatory inline
- You only reference it once and it is short

## Referencing a CTE Multiple Times

One advantage CTEs have over derived tables: you can reference the same
CTE multiple times in the same query.

```sql
WITH vehicle_service_stats AS (
    SELECT
        vehicle_id,
        COUNT(*)                         AS service_count,
        SUM(labor_cost + parts_cost)     AS total_cost,
        MAX(order_date)                  AS last_service
    FROM service_orders
    GROUP BY vehicle_id
)
SELECT
    v.year,
    v.make,
    v.model,
    vss.service_count,
    vss.total_cost,
    vss.last_service,
    -- Compare this vehicle to average service cost across all vehicles
    vss.total_cost - AVG(vss.total_cost) OVER () AS diff_from_avg
FROM vehicles v
JOIN vehicle_service_stats vss ON v.id = vss.vehicle_id
ORDER BY vss.total_cost DESC;
```

## Recursive CTEs

Recursive CTEs call themselves to traverse hierarchical data - things like
org charts, category trees, or bill-of-materials structures.

The pattern: define a base case (the starting point) and a recursive case
(how to walk to the next level), joined with UNION ALL.

```sql
-- Generate a sequence of numbers 1 through 12 (months)
WITH RECURSIVE months AS (
    SELECT 1 AS n          -- base case
    UNION ALL
    SELECT n + 1           -- recursive case
    FROM months
    WHERE n < 12           -- stop condition
)
SELECT n AS month FROM months;
```

The salespersons table has a real `manager_id` column - James and Maria
are managers (manager_id NULL), and the other six each report to one of
them. This is a two-level hierarchy, which makes it a straightforward
recursive CTE to traverse.

```sql
-- Walk the management hierarchy starting from Kevin (id = 3) up to the top
WITH RECURSIVE org_chart AS (
    -- Base case: start with the employee you want to trace
    SELECT id, first_name, last_name, manager_id, 0 AS level
    FROM salespersons
    WHERE id = 3

    UNION ALL

    -- Recursive case: find the manager of the current row
    SELECT s.id, s.first_name, s.last_name, s.manager_id, oc.level + 1
    FROM salespersons s
    JOIN org_chart oc ON s.id = oc.manager_id
)
SELECT
    level,
    CONCAT(first_name, ' ', last_name) AS name,
    CASE level WHEN 0 THEN 'Employee' ELSE 'Manager' END AS role
FROM org_chart;
```

This returns Kevin at level 0, then his manager James at level 1.

You can also go the other direction - start at the top and walk down
to show everyone in the chain of command under a given manager:

```sql
-- Everyone who reports to James (id = 1), directly or indirectly
WITH RECURSIVE reports AS (
    -- Base case: start with the manager
    SELECT id, first_name, last_name, manager_id, 0 AS level
    FROM salespersons
    WHERE id = 1

    UNION ALL

    -- Recursive case: find anyone who reports to the current row
    SELECT s.id, s.first_name, s.last_name, s.manager_id, r.level + 1
    FROM salespersons s
    JOIN reports r ON s.manager_id = r.id
)
SELECT
    level,
    CONCAT(first_name, ' ', last_name) AS name
FROM reports
ORDER BY level, last_name;
```

---

Next: [Views](10-VIEWS.md)
