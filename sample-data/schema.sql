-- mysql-guide sample database schema
-- Fictional auto dealership. Run this file first, then data.sql.

CREATE DATABASE IF NOT EXISTS dealership;
USE dealership;

CREATE TABLE IF NOT EXISTS salespersons (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    first_name  VARCHAR(50)  NOT NULL,
    last_name   VARCHAR(50)  NOT NULL,
    email       VARCHAR(100) NOT NULL,
    hire_date   DATE         NOT NULL,
    location    VARCHAR(50)  NOT NULL,
    manager_id  INT          NULL,
    FOREIGN KEY (manager_id) REFERENCES salespersons(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS customers (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    first_name  VARCHAR(50)  NOT NULL,
    last_name   VARCHAR(50)  NOT NULL,
    email       VARCHAR(100) NOT NULL,
    phone       VARCHAR(20),
    city        VARCHAR(50),
    state       CHAR(2),
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS vehicles (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    year        SMALLINT     NOT NULL,
    make        VARCHAR(50)  NOT NULL,
    model       VARCHAR(50)  NOT NULL,
    trim        VARCHAR(50),
    color       VARCHAR(30),
    vin         VARCHAR(17)  NOT NULL UNIQUE,
    price       DECIMAL(10,2) NOT NULL,
    mileage     INT          NOT NULL DEFAULT 0,
    status      ENUM('available', 'sold', 'service') NOT NULL DEFAULT 'available'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS sales (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    customer_id     INT          NOT NULL,
    vehicle_id      INT          NOT NULL,
    salesperson_id  INT          NOT NULL,
    sale_date       DATE         NOT NULL,
    sale_price      DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id)    REFERENCES customers(id),
    FOREIGN KEY (vehicle_id)     REFERENCES vehicles(id),
    FOREIGN KEY (salesperson_id) REFERENCES salespersons(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS service_orders (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT          NOT NULL,
    vehicle_id  INT          NOT NULL,
    order_date  DATE         NOT NULL,
    description TEXT,
    labor_cost  DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    parts_cost  DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    status      ENUM('open', 'in_progress', 'completed') NOT NULL DEFAULT 'open',
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (vehicle_id)  REFERENCES vehicles(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
