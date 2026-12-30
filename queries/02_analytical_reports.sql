-- Task 5: Analytical reporting on sales, customers and operations
-- Revenue = quantity * unit_price * (1 - discount_pct/100); realised revenue = 'Delivered' orders only
USE enterprise_bi_db;

-- ======================== SALES ========================

-- S1. Revenue by region and category (matrix)
SELECT s.region,
       ROUND(SUM(CASE WHEN c.category_name='Electronics'            THEN oi.quantity*oi.unit_price*(1-oi.discount_pct/100) END)/1e6,1) AS electronics_m,
       ROUND(SUM(CASE WHEN c.category_name='Fashion'                THEN oi.quantity*oi.unit_price*(1-oi.discount_pct/100) END)/1e6,1) AS fashion_m,
       ROUND(SUM(CASE WHEN c.category_name='Home & Kitchen'         THEN oi.quantity*oi.unit_price*(1-oi.discount_pct/100) END)/1e6,1) AS home_kitchen_m,
       ROUND(SUM(CASE WHEN c.category_name='Beauty & Personal Care' THEN oi.quantity*oi.unit_price*(1-oi.discount_pct/100) END)/1e6,1) AS beauty_m,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/1e6,1) AS total_revenue_m
FROM orders o JOIN stores s ON s.store_id=o.store_id
JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON p.product_id=oi.product_id
JOIN categories c ON c.category_id=p.category_id
WHERE o.order_status='Delivered' GROUP BY s.region ORDER BY total_revenue_m DESC;

-- S2. Quarterly revenue (seasonality)
SELECT YEAR(o.order_date) AS yr, QUARTER(o.order_date) AS qtr,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/1e6,2) AS revenue_m
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
WHERE o.order_status='Delivered' GROUP BY yr, qtr ORDER BY yr, qtr;

-- S3. Discount impact on units and margin
SELECT oi.discount_pct, COUNT(*) AS order_lines, ROUND(AVG(oi.quantity),2) AS avg_qty,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/1e6,2) AS revenue_m,
       ROUND(100*SUM(oi.quantity*(oi.unit_price*(1-oi.discount_pct/100)-p.cost_price))
             /SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS margin_pct
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON p.product_id=oi.product_id
WHERE o.order_status='Delivered' GROUP BY oi.discount_pct ORDER BY oi.discount_pct;

-- S4. Best 3 and worst 3 stores by revenue
(SELECT 'Best' AS grp, s.store_name, ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/1e6,2) AS revenue_m
 FROM orders o JOIN stores s ON s.store_id=o.store_id JOIN order_items oi ON oi.order_id=o.order_id
 WHERE o.order_status='Delivered' GROUP BY s.store_id, s.store_name ORDER BY revenue_m DESC LIMIT 3)
UNION ALL
(SELECT 'Worst', s.store_name, ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/1e6,2)
 FROM orders o JOIN stores s ON s.store_id=o.store_id JOIN order_items oi ON oi.order_id=o.order_id
 WHERE o.order_status='Delivered' GROUP BY s.store_id, s.store_name ORDER BY 3 ASC LIMIT 3);

-- S5. Payment method mix
SELECT o.payment_method, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100*COUNT(DISTINCT o.order_id)/(SELECT COUNT(*) FROM orders WHERE order_status='Delivered'),2) AS pct_of_orders
FROM orders o WHERE o.order_status='Delivered' GROUP BY o.payment_method ORDER BY orders DESC;

-- ======================== CUSTOMERS ========================

-- C1. Revenue and order value by customer segment
SELECT c.segment, COUNT(DISTINCT c.customer_id) AS customers, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/1e6,2) AS revenue_m,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/COUNT(DISTINCT o.order_id),0) AS avg_order_value
FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.order_status='Delivered'
JOIN order_items oi ON oi.order_id=o.order_id GROUP BY c.segment ORDER BY revenue_m DESC;

-- C2. RFM segmentation (as of 2025-12-31): Recency, Frequency, Monetary scored 1-4
WITH rfm AS (
  SELECT o.customer_id,
         DATEDIFF('2025-12-31', MAX(o.order_date)) AS recency_days,
         COUNT(DISTINCT o.order_id) AS frequency,
         SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)) AS monetary
  FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
  WHERE o.order_status='Delivered' GROUP BY o.customer_id),
scored AS (
  SELECT *, NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
            NTILE(4) OVER (ORDER BY frequency) AS f_score,
            NTILE(4) OVER (ORDER BY monetary) AS m_score FROM rfm)
SELECT CASE WHEN r_score>=3 AND f_score>=3 AND m_score>=3 THEN 'Champions'
            WHEN f_score>=3 AND m_score>=3 THEN 'Loyal (slipping)'
            WHEN r_score>=3 THEN 'Recent / Promising'
            WHEN r_score=1 AND f_score<=2 THEN 'At risk'
            ELSE 'Needs attention' END AS rfm_segment,
       COUNT(*) AS customers, ROUND(SUM(monetary)/1e6,2) AS revenue_m, ROUND(AVG(recency_days),0) AS avg_recency_days
FROM scored GROUP BY rfm_segment ORDER BY revenue_m DESC;

-- C3. Top 10 customers by lifetime value
SELECT c.customer_id, c.customer_name, c.city, c.segment, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),0) AS lifetime_value
FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.order_status='Delivered'
JOIN order_items oi ON oi.order_id=o.order_id
GROUP BY c.customer_id, c.customer_name, c.city, c.segment ORDER BY lifetime_value DESC LIMIT 10;

-- C4. New customers by signup year and their revenue to date
SELECT YEAR(c.signup_date) AS signup_year, COUNT(DISTINCT c.customer_id) AS customers,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/COUNT(DISTINCT c.customer_id),0) AS revenue_per_customer
FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.order_status='Delivered'
JOIN order_items oi ON oi.order_id=o.order_id GROUP BY signup_year ORDER BY signup_year;

-- C5. Revenue by customer city (top 5)
SELECT c.city, COUNT(DISTINCT c.customer_id) AS customers,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/1e6,2) AS revenue_m
FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.order_status='Delivered'
JOIN order_items oi ON oi.order_id=o.order_id GROUP BY c.city ORDER BY revenue_m DESC LIMIT 5;

-- ======================== OPERATIONS ========================

-- O1. Delivery performance by carrier: late % and average delay
SELECT carrier, COUNT(*) AS shipments,
       ROUND(100*SUM(delivery_date > ship_date + INTERVAL promised_days DAY)/COUNT(*),2) AS late_pct,
       ROUND(AVG(GREATEST(DATEDIFF(delivery_date, ship_date + INTERVAL promised_days DAY),0)),2) AS avg_delay_days
FROM shipments GROUP BY carrier ORDER BY late_pct DESC;

-- O2. Late deliveries by store region (via the order's store)
SELECT s.region, COUNT(*) AS shipments,
       ROUND(100*SUM(sh.delivery_date > sh.ship_date + INTERVAL sh.promised_days DAY)/COUNT(*),2) AS late_pct
FROM shipments sh JOIN orders o ON o.order_id=sh.order_id JOIN stores s ON s.store_id=o.store_id
GROUP BY s.region ORDER BY late_pct DESC;

-- O3. Order-to-ship lag (days between order and dispatch), by carrier
SELECT sh.carrier, ROUND(AVG(DATEDIFF(sh.ship_date, o.order_date)),2) AS avg_days_to_ship
FROM shipments sh JOIN orders o ON o.order_id=sh.order_id GROUP BY sh.carrier ORDER BY avg_days_to_ship;

-- O4. Stock health: products at or below reorder level, by category
SELECT c.category_name, COUNT(*) AS low_stock_items,
       ROUND(100*COUNT(*)/(SELECT COUNT(*) FROM inventory),2) AS pct_of_all_inventory_rows
FROM inventory i JOIN products p ON p.product_id=i.product_id JOIN categories c ON c.category_id=p.category_id
WHERE i.quantity_on_hand <= i.reorder_level GROUP BY c.category_name ORDER BY low_stock_items DESC;

-- O5. Return rate by category and by channel
SELECT c.category_name,
       ROUND(100*COUNT(DISTINCT CASE WHEN o.order_status='Returned' THEN o.order_id END)/COUNT(DISTINCT o.order_id),2) AS return_rate_pct
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON p.product_id=oi.product_id
JOIN categories c ON c.category_id=p.category_id GROUP BY c.category_name ORDER BY return_rate_pct DESC;

SELECT channel, COUNT(*) AS orders,
       ROUND(100*SUM(order_status='Returned')/COUNT(*),2) AS return_rate_pct,
       ROUND(100*SUM(order_status='Cancelled')/COUNT(*),2) AS cancel_rate_pct
FROM orders GROUP BY channel;

-- O6. Staffing productivity: orders per employee by store
SELECT s.store_name, COUNT(DISTINCT e.employee_id) AS employees,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(COUNT(DISTINCT o.order_id)/COUNT(DISTINCT e.employee_id),1) AS orders_per_employee
FROM stores s JOIN employees e ON e.store_id=s.store_id LEFT JOIN orders o ON o.store_id=s.store_id
GROUP BY s.store_id, s.store_name ORDER BY orders_per_employee DESC;
