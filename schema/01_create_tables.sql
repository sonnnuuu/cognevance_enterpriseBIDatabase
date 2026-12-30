-- Enterprise BI Database System | Cognevance Project 3
-- Normalized (3NF) retail-chain schema, MySQL 8 / MariaDB 10.5+
DROP DATABASE IF EXISTS enterprise_bi_db;
CREATE DATABASE enterprise_bi_db CHARACTER SET utf8mb4;
USE enterprise_bi_db;

CREATE TABLE categories (
    category_id   INT PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL UNIQUE
);
CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id  INT NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    cost_price   DECIMAL(10,2) NOT NULL CHECK (cost_price > 0),
    supplier     VARCHAR(80) NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);
CREATE TABLE stores (
    store_id    INT PRIMARY KEY,
    store_name  VARCHAR(80) NOT NULL,
    city        VARCHAR(60) NOT NULL,
    state       VARCHAR(60) NOT NULL,
    region      ENUM('North','South','East','West') NOT NULL,
    opened_date DATE NOT NULL
);
CREATE TABLE employees (
    employee_id    INT PRIMARY KEY,
    employee_name  VARCHAR(100) NOT NULL,
    store_id       INT NOT NULL,
    role           VARCHAR(40) NOT NULL,
    hire_date      DATE NOT NULL,
    monthly_salary DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);
CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email         VARCHAR(120) NOT NULL UNIQUE,
    city          VARCHAR(60) NOT NULL,
    state         VARCHAR(60) NOT NULL,
    signup_date   DATE NOT NULL,
    segment       ENUM('Regular','Premium','Corporate') NOT NULL
);
CREATE TABLE orders (
    order_id       INT PRIMARY KEY,
    customer_id    INT NOT NULL,
    store_id       INT NOT NULL,
    employee_id    INT NOT NULL,
    order_date     DATE NOT NULL,
    channel        ENUM('In-Store','Online') NOT NULL,
    order_status   ENUM('Delivered','Cancelled','Returned') NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id)    REFERENCES stores(store_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(10,2) NOT NULL,
    discount_pct  INT NOT NULL DEFAULT 0 CHECK (discount_pct BETWEEN 0 AND 100),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE inventory (
    store_id          INT NOT NULL,
    product_id        INT NOT NULL,
    quantity_on_hand  INT NOT NULL CHECK (quantity_on_hand >= 0),
    reorder_level     INT NOT NULL,
    last_restock_date DATE NOT NULL,
    PRIMARY KEY (store_id, product_id),
    FOREIGN KEY (store_id)   REFERENCES stores(store_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE shipments (
    shipment_id     INT PRIMARY KEY,
    order_id        INT NOT NULL UNIQUE,
    carrier         VARCHAR(40) NOT NULL,
    ship_date       DATE NOT NULL,
    delivery_date   DATE NOT NULL,
    promised_days   INT NOT NULL,
    shipment_status ENUM('Delivered','Returned') NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
-- NOTE: add performance indexes in Step 3 (after running EXPLAIN on slow queries).
