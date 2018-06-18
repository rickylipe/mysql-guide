# Views

A view is a saved SELECT query that you can treat like a table. It does not
store data - it stores the query definition. Every time you select from a
view, MySQL runs the underlying query and returns the result.

Views are useful for:
- Hiding complexity behind a simple name
- Reusing complex queries without copy-pasting SQL
- Restricting what columns or rows a user can see
- Presenting a consistent interface when the underlying schema changes

## Creating a View

```sql
CREATE VIEW view_name AS
SELECT ...;
```

```sql
-- A view showing full sale details with customer and vehicle info
CREATE VIEW sale_details AS
SELECT
    s.id                                        AS sale_id,
    s.sale_date,
    s.sale_price,
    CONCAT(c.first_name, ' ', c.last_name)   AS customer_name,
    c.city,
    c.state,
    v.year,
    v.make,
    v.model,
    v.vin,
    CONCAT(sp.first_name, ' ', sp.last_name) AS salesperson_name,
    sp.location
FROM sales s
JOIN customers    c  ON s.customer_id    = c.id
JOIN vehicles     v  ON s.vehicle_id     = v.id
JOIN salespersons sp ON s.salesperson_id = sp.id;
```

Now you can query this view like a table:

```sql
SELECT * FROM sale_details WHERE state = 'MO' ORDER BY sale_date DESC;

SELECT salesperson_name, COUNT(*) AS deals, SUM(sale_price) AS revenue
FROM sale_details
GROUP BY salesperson_name
ORDER BY revenue DESC;
```

## More View Examples

```sql
-- Active service orders with customer and vehicle info
CREATE VIEW open_service_orders AS
SELECT
    so.id,
    so.order_date,
    so.description,
    so.labor_cost,
    so.parts_cost,
    so.labor_cost + so.parts_cost AS total_cost,
    so.status,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.phone,
    v.year,
    v.make,
    v.model,
    v.vin
FROM service_orders so
JOIN customers c ON so.customer_id = c.id
JOIN vehicles  v ON so.vehicle_id  = v.id
WHERE so.status IN ('open', 'in_progress');
```

```sql
-- Available inventory with calculated fields
CREATE VIEW available_inventory AS
SELECT
    id,
    year,
    make,
    model,
    trim,
    color,
    price,
    mileage,
    CASE
        WHEN mileage = 0    THEN 'New'
        WHEN mileage < 30000 THEN 'Low Mileage'
        WHEN mileage < 60000 THEN 'Mid Mileage'
        ELSE 'High Mileage'
    END AS mileage_category
FROM vehicles
WHERE status = 'available'
ORDER BY price;
```

## Viewing Existing Views

```sql
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- See the definition of a view
SHOW CREATE VIEW sale_details;
```

## Updating a View

```sql
CREATE OR REPLACE VIEW sale_details AS
SELECT
    -- updated query here
    ...;
```

`CREATE OR REPLACE` updates the view if it exists, creates it if it does not.

## Dropping a View

```sql
DROP VIEW IF EXISTS sale_details;
DROP VIEW IF EXISTS open_service_orders;
DROP VIEW IF EXISTS available_inventory;
```

## Views vs CTEs

Both give named query logic a name. The difference:

| | View | CTE |
|---|---|---|
| Stored in database | yes | no |
| Available across sessions | yes | no |
| Reusable by other users | yes | no |
| Visible in SHOW TABLES | yes | no |

Use a view when you want the query available permanently to anyone with
access to the database. Use a CTE when you need named logic just for
a single query.

## Updatable Views

Simple views (those without joins, GROUP BY, DISTINCT, or subqueries) can
be used for INSERT and UPDATE operations. The changes flow through to the
underlying table.

Views based on joins or aggregates are read-only.

```sql
-- This simple view is updatable
CREATE VIEW available_vehicles AS
SELECT id, year, make, model, price, status
FROM vehicles
WHERE status = 'available';

-- This will update the underlying vehicles table
UPDATE available_vehicles SET price = 28000 WHERE id = 39;
```

---

Next: [Real-World Examples](EXAMPLES.md)
