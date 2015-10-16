# Real-World Examples

Full queries combining multiple concepts from the guide.

Examples are grouped by the minimum MySQL version required to run them.

---

## MySQL 5.5+ Examples

### Salesperson Performance Summary

```sql
SELECT
    CONCAT(sp.first_name, ' ', sp.last_name) AS salesperson,
    sp.location,
    COUNT(s.id)                               AS total_deals,
    SUM(s.sale_price)                         AS total_revenue,
    ROUND(AVG(s.sale_price), 2)               AS avg_deal_size,
    MAX(s.sale_price)                         AS biggest_deal
FROM salespersons sp
LEFT JOIN sales s ON sp.id = s.salesperson_id
GROUP BY sp.id, sp.first_name, sp.last_name, sp.location
ORDER BY total_revenue DESC;
```

---

### Inventory Aging Report

```sql
SELECT
    v.id,
    v.year,
    v.make,
    v.model,
    v.trim,
    v.color,
    v.price,
    v.mileage,
    DATEDIFF(CURDATE(), MIN(so.order_date)) AS days_in_inventory,
    CASE
        WHEN DATEDIFF(CURDATE(), MIN(so.order_date)) < 30  THEN 'Fresh'
        WHEN DATEDIFF(CURDATE(), MIN(so.order_date)) < 60  THEN 'Aging'
        WHEN DATEDIFF(CURDATE(), MIN(so.order_date)) < 90  THEN 'Stale'
        ELSE 'Must Move'
    END AS age_category
FROM vehicles v
LEFT JOIN service_orders so ON v.id = so.vehicle_id
WHERE v.status = 'available'
GROUP BY v.id, v.year, v.make, v.model, v.trim, v.color, v.price, v.mileage
ORDER BY days_in_inventory DESC;
```

---

### Service Department Revenue by Make

```sql
SELECT
    v.make,
    COUNT(DISTINCT so.customer_id)               AS unique_customers,
    COUNT(so.id)                                 AS total_orders,
    SUM(so.labor_cost)                           AS labor_revenue,
    SUM(so.parts_cost)                           AS parts_revenue,
    SUM(so.labor_cost + so.parts_cost)           AS total_revenue,
    ROUND(AVG(so.labor_cost + so.parts_cost), 2) AS avg_ticket,
    ROUND(
        SUM(so.parts_cost)
        / NULLIF(SUM(so.labor_cost + so.parts_cost), 0) * 100,
        1
    ) AS parts_pct
FROM service_orders so
JOIN vehicles v ON so.vehicle_id = v.id
WHERE so.status = 'completed'
GROUP BY v.make
ORDER BY total_revenue DESC;
```

---

### Finding Duplicate Customer Records

```sql
SELECT
    first_name,
    last_name,
    city,
    COUNT(*)                           AS record_count,
    GROUP_CONCAT(id ORDER BY id)       AS customer_ids,
    GROUP_CONCAT(email ORDER BY id)    AS emails
FROM customers
GROUP BY first_name, last_name, city
HAVING COUNT(*) > 1
ORDER BY last_name, first_name;
```

---

### Vehicles That Have Never Been Serviced

```sql
SELECT
    v.year,
    v.make,
    v.model,
    v.vin,
    v.status
FROM vehicles v
LEFT JOIN service_orders so ON v.id = so.vehicle_id
WHERE so.id IS NULL
ORDER BY v.year DESC;
```

---

### Monthly Sales Summary

```sql
SELECT
    YEAR(sale_date)  AS year,
    MONTH(sale_date) AS month,
    COUNT(*)         AS deals,
    SUM(sale_price)  AS revenue,
    ROUND(AVG(sale_price), 2) AS avg_deal
FROM sales
GROUP BY YEAR(sale_date), MONTH(sale_date)
ORDER BY year, month;
```

---

## MySQL 8.0+ Examples

*Requires MySQL 8.0. Uses window functions and CTEs.*

### Sales Performance Dashboard (with month-over-month comparison)

```sql
WITH monthly_sales AS (
    SELECT
        YEAR(sale_date)  AS year,
        MONTH(sale_date) AS month,
        COUNT(*)         AS deals,
        SUM(sale_price)  AS revenue,
        AVG(sale_price)  AS avg_deal
    FROM sales
    GROUP BY YEAR(sale_date), MONTH(sale_date)
)
SELECT
    year,
    month,
    deals,
    revenue,
    ROUND(avg_deal, 2) AS avg_deal,
    LAG(revenue) OVER (ORDER BY year, month) AS prev_month,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY year, month))
        / LAG(revenue) OVER (ORDER BY year, month) * 100,
        1
    ) AS pct_change
FROM monthly_sales
ORDER BY year, month;
```

---

### Salesperson Leaderboard with Ranking

```sql
SELECT
    CONCAT(sp.first_name, ' ', sp.last_name) AS salesperson,
    sp.location,
    COUNT(s.id)                               AS total_deals,
    SUM(s.sale_price)                         AS total_revenue,
    ROUND(AVG(s.sale_price), 2)               AS avg_deal_size,
    MAX(s.sale_price)                         AS biggest_deal,
    RANK() OVER (ORDER BY SUM(s.sale_price) DESC) AS revenue_rank
FROM salespersons sp
LEFT JOIN sales s ON sp.id = s.salesperson_id
GROUP BY sp.id, sp.first_name, sp.last_name, sp.location
ORDER BY total_revenue DESC;
```

---

### Customer Lifetime Value

```sql
WITH customer_sales AS (
    SELECT
        customer_id,
        COUNT(*)        AS purchase_count,
        SUM(sale_price) AS vehicle_spend,
        MIN(sale_date)  AS first_purchase,
        MAX(sale_date)  AS last_purchase
    FROM sales
    GROUP BY customer_id
),
customer_service AS (
    SELECT
        customer_id,
        COUNT(*)                         AS service_visits,
        SUM(labor_cost + parts_cost)     AS service_spend
    FROM service_orders
    GROUP BY customer_id
)
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer,
    c.city,
    c.state,
    COALESCE(cs.purchase_count, 0)          AS purchases,
    COALESCE(cs.vehicle_spend, 0)           AS vehicle_spend,
    COALESCE(svc.service_visits, 0)         AS service_visits,
    COALESCE(svc.service_spend, 0)          AS service_spend,
    COALESCE(cs.vehicle_spend, 0)
        + COALESCE(svc.service_spend, 0)    AS total_lifetime_value,
    cs.first_purchase,
    cs.last_purchase
FROM customers c
LEFT JOIN customer_sales   cs  ON c.id = cs.customer_id
LEFT JOIN customer_service svc ON c.id = svc.customer_id
ORDER BY total_lifetime_value DESC;
```

---

### Customers Due for Service

```sql
WITH last_service AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_service_date
    FROM service_orders
    WHERE status = 'completed'
    GROUP BY customer_id
)
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer,
    c.email,
    c.phone,
    ls.last_service_date,
    DATEDIFF(CURDATE(), ls.last_service_date) AS days_since_service
FROM customers c
JOIN last_service ls ON c.id = ls.customer_id
WHERE ls.last_service_date < DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
ORDER BY ls.last_service_date ASC;
```

---

### Top Vehicles by Total Revenue (Sales + Service)

```sql
WITH vehicle_sales_revenue AS (
    SELECT vehicle_id, sale_price AS revenue, 'sale' AS type
    FROM sales
),
vehicle_service_revenue AS (
    SELECT vehicle_id, labor_cost + parts_cost AS revenue, 'service' AS type
    FROM service_orders
    WHERE status = 'completed'
),
all_revenue AS (
    SELECT * FROM vehicle_sales_revenue
    UNION ALL
    SELECT * FROM vehicle_service_revenue
)
SELECT
    v.year,
    v.make,
    v.model,
    v.vin,
    SUM(CASE WHEN ar.type = 'sale'    THEN ar.revenue ELSE 0 END) AS sale_revenue,
    SUM(CASE WHEN ar.type = 'service' THEN ar.revenue ELSE 0 END) AS service_revenue,
    SUM(ar.revenue)                                                AS total_revenue
FROM vehicles v
JOIN all_revenue ar ON v.id = ar.vehicle_id
GROUP BY v.id, v.year, v.make, v.model, v.vin
ORDER BY total_revenue DESC
LIMIT 20;
```
