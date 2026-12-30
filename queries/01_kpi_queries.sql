-- Task 4: Reporting queries for business KPIs
-- Revenue = quantity * unit_price * (1 - discount_pct/100); realised revenue = 'Delivered' orders only
USE enterprise_bi_db;

-- KPI 1. Headline numbers: revenue, profit, margin, orders, average order value
SELECT COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS revenue,
       ROUND(SUM(oi.quantity*(oi.unit_price*(1-oi.discount_pct/100)-p.cost_price)),2) AS profit,
       ROUND(100*SUM(oi.quantity*(oi.unit_price*(1-oi.discount_pct/100)-p.cost_price))
             /SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS profit_margin_pct,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/COUNT(DISTINCT o.order_id),2) AS avg_order_value
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON p.product_id=oi.product_id
WHERE o.order_status='Delivered';

-- KPI 2. Yearly revenue and year-over-year growth
WITH y AS (
  SELECT YEAR(o.order_date) yr, SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)) revenue
  FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
  WHERE o.order_status='Delivered' GROUP BY yr)
SELECT yr, ROUND(revenue,2) AS revenue,
       ROUND(100*(revenue-LAG(revenue) OVER (ORDER BY yr))/LAG(revenue) OVER (ORDER BY yr),2) AS yoy_growth_pct
FROM y;

-- KPI 3. Monthly revenue and month-over-month growth
WITH m AS (
  SELECT DATE_FORMAT(o.order_date,'%Y-%m') ym, SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)) revenue
  FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
  WHERE o.order_status='Delivered' GROUP BY ym)
SELECT ym, ROUND(revenue,2) AS revenue,
       ROUND(100*(revenue-LAG(revenue) OVER (ORDER BY ym))/LAG(revenue) OVER (ORDER BY ym),2) AS mom_growth_pct
FROM m ORDER BY ym;

-- KPI 4. Revenue, profit and rank by store
SELECT s.store_name, s.region,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS revenue,
       ROUND(SUM(oi.quantity*(oi.unit_price*(1-oi.discount_pct/100)-p.cost_price)),2) AS profit,
       RANK() OVER (ORDER BY SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)) DESC) AS revenue_rank
FROM orders o JOIN stores s ON s.store_id=o.store_id
JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON p.product_id=oi.product_id
WHERE o.order_status='Delivered'
GROUP BY s.store_id, s.store_name, s.region ORDER BY revenue_rank;

-- KPI 5. Revenue per employee (average) by store
SELECT s.store_name, COUNT(DISTINCT e.employee_id) AS employees,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100))/COUNT(DISTINCT e.employee_id),2) AS revenue_per_employee
FROM stores s JOIN employees e ON e.store_id=s.store_id
JOIN orders o ON o.store_id=s.store_id AND o.order_status='Delivered'
JOIN order_items oi ON oi.order_id=o.order_id
GROUP BY s.store_id, s.store_name ORDER BY revenue_per_employee DESC;

-- KPI 6. Category revenue, profit and margin
SELECT c.category_name,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS revenue,
       ROUND(100*SUM(oi.quantity*(oi.unit_price*(1-oi.discount_pct/100)-p.cost_price))
             /SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS margin_pct
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
JOIN products p ON p.product_id=oi.product_id JOIN categories c ON c.category_id=p.category_id
WHERE o.order_status='Delivered' GROUP BY c.category_id, c.category_name ORDER BY revenue DESC;

-- KPI 7. Top 10 products by revenue
SELECT p.product_name, c.category_name, SUM(oi.quantity) AS units,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
JOIN products p ON p.product_id=oi.product_id JOIN categories c ON c.category_id=p.category_id
WHERE o.order_status='Delivered' GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY revenue DESC LIMIT 10;

-- KPI 8. Customer retention: share of 2024 buyers who bought again in 2025
SELECT COUNT(DISTINCT a.customer_id) AS buyers_2024,
       COUNT(DISTINCT b.customer_id) AS retained_in_2025,
       ROUND(100*COUNT(DISTINCT b.customer_id)/COUNT(DISTINCT a.customer_id),2) AS retention_rate_pct
FROM orders a
LEFT JOIN orders b ON b.customer_id=a.customer_id AND YEAR(b.order_date)=2025 AND b.order_status='Delivered'
WHERE YEAR(a.order_date)=2024 AND a.order_status='Delivered';

-- KPI 9. Repeat vs one-time customers
SELECT CASE WHEN n=1 THEN 'One-time' ELSE 'Repeat' END AS customer_type, COUNT(*) AS customers
FROM (SELECT customer_id, COUNT(*) n FROM orders WHERE order_status='Delivered' GROUP BY customer_id) t
GROUP BY customer_type;

-- KPI 10. Inventory turnover by category (2025 cost of goods sold / current stock value at cost)
SELECT c.category_name,
       ROUND(cogs.cost_sold,0) AS cogs_2025, ROUND(stock.stock_value,0) AS stock_value_at_cost,
       ROUND(cogs.cost_sold/stock.stock_value,2) AS inventory_turnover
FROM categories c
JOIN (SELECT p.category_id, SUM(oi.quantity*p.cost_price) cost_sold
      FROM orders o JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON p.product_id=oi.product_id
      WHERE o.order_status='Delivered' AND YEAR(o.order_date)=2025 GROUP BY p.category_id) cogs ON cogs.category_id=c.category_id
JOIN (SELECT p.category_id, SUM(i.quantity_on_hand*p.cost_price) stock_value
      FROM inventory i JOIN products p ON p.product_id=i.product_id GROUP BY p.category_id) stock ON stock.category_id=c.category_id
ORDER BY inventory_turnover DESC;

-- KPI 11. On-time delivery % by carrier
SELECT carrier, COUNT(*) AS shipments,
       ROUND(100*SUM(delivery_date <= ship_date + INTERVAL promised_days DAY)/COUNT(*),2) AS on_time_pct,
       ROUND(AVG(DATEDIFF(delivery_date, ship_date)),2) AS avg_delivery_days
FROM shipments GROUP BY carrier ORDER BY on_time_pct DESC;

-- KPI 12. Order status rates (cancellation and return)
SELECT order_status, COUNT(*) AS orders, ROUND(100*COUNT(*)/(SELECT COUNT(*) FROM orders),2) AS pct_of_orders
FROM orders GROUP BY order_status;

-- KPI 13. Channel mix: online vs in-store
SELECT o.channel, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
WHERE o.order_status='Delivered' GROUP BY o.channel;
