-- Task 6: Views for Power BI / Tableau
USE enterprise_bi_db;

-- Sales fact: one row per order line, with revenue, cost and profit already calculated
CREATE OR REPLACE VIEW vw_sales_fact AS
SELECT oi.order_item_id, o.order_id, o.order_date, o.customer_id, o.store_id, o.employee_id,
       oi.product_id, o.channel, o.order_status, o.payment_method,
       oi.quantity, oi.unit_price, oi.discount_pct,
       ROUND(oi.quantity*oi.unit_price*(1-oi.discount_pct/100),2) AS revenue,
       ROUND(oi.quantity*p.cost_price,2) AS cost,
       ROUND(oi.quantity*(oi.unit_price*(1-oi.discount_pct/100)-p.cost_price),2) AS profit
FROM order_items oi JOIN orders o ON o.order_id=oi.order_id JOIN products p ON p.product_id=oi.product_id;

-- Product dimension with category
CREATE OR REPLACE VIEW vw_dim_product AS
SELECT p.product_id, p.product_name, c.category_name, p.supplier, p.unit_price, p.cost_price
FROM products p JOIN categories c ON c.category_id=p.category_id;

-- Inventory status with a stock flag
CREATE OR REPLACE VIEW vw_inventory_status AS
SELECT i.store_id, i.product_id, i.quantity_on_hand, i.reorder_level,
       ROUND(i.quantity_on_hand*p.cost_price,2) AS stock_value,
       CASE WHEN i.quantity_on_hand=0 THEN 'Out of stock'
            WHEN i.quantity_on_hand<=i.reorder_level THEN 'Low stock'
            ELSE 'OK' END AS stock_status
FROM inventory i JOIN products p ON p.product_id=i.product_id;

-- Shipment performance with a late flag
CREATE OR REPLACE VIEW vw_shipment_performance AS
SELECT sh.shipment_id, sh.order_id, o.store_id, sh.carrier, sh.ship_date, sh.delivery_date, sh.promised_days,
       DATEDIFF(sh.delivery_date, sh.ship_date) AS delivery_days,
       CASE WHEN sh.delivery_date > sh.ship_date + INTERVAL sh.promised_days DAY THEN 1 ELSE 0 END AS is_late
FROM shipments sh JOIN orders o ON o.order_id=sh.order_id;

-- Customer summary (lifetime value, orders, last order)
CREATE OR REPLACE VIEW vw_customer_summary AS
SELECT c.customer_id, c.customer_name, c.city, c.state, c.segment, c.signup_date,
       COUNT(DISTINCT f.order_id) AS delivered_orders,
       COALESCE(ROUND(SUM(f.revenue),2),0) AS lifetime_value,
       MAX(f.order_date) AS last_order_date
FROM customers c LEFT JOIN vw_sales_fact f ON f.customer_id=c.customer_id AND f.order_status='Delivered'
GROUP BY c.customer_id, c.customer_name, c.city, c.state, c.segment, c.signup_date;

-- Checks
SELECT COUNT(*) AS fact_rows, ROUND(SUM(revenue)/1e6,1) AS delivered_revenue_m FROM vw_sales_fact WHERE order_status='Delivered';
SELECT stock_status, COUNT(*) FROM vw_inventory_status GROUP BY stock_status;
SELECT carrier, ROUND(100*AVG(is_late),1) AS late_pct FROM vw_shipment_performance GROUP BY carrier;
