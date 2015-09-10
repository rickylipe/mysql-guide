-- mysql-guide sample views. Run schema.sql and data.sql first.

USE dealership;

CREATE OR REPLACE VIEW sale_details AS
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

CREATE OR REPLACE VIEW open_service_orders AS
SELECT
    so.id,
    so.order_date,
    so.description,
    so.labor_cost,
    so.parts_cost,
    so.labor_cost + so.parts_cost           AS total_cost,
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

CREATE OR REPLACE VIEW available_inventory AS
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
        WHEN mileage = 0     THEN 'New'
        WHEN mileage < 30000 THEN 'Low Mileage'
        WHEN mileage < 60000 THEN 'Mid Mileage'
        ELSE 'High Mileage'
    END AS mileage_category
FROM vehicles
WHERE status = 'available'
ORDER BY price;
