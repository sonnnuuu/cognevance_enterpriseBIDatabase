-- Task 3: Stored procedures
USE enterprise_bi_db;
DROP PROCEDURE IF EXISTS sp_monthly_sales_report;
DROP PROCEDURE IF EXISTS sp_restock_alert;
DROP PROCEDURE IF EXISTS sp_employee_performance;

DELIMITER //

-- 1) Sales summary for a month, by store
CREATE PROCEDURE sp_monthly_sales_report(IN p_year INT, IN p_month INT)
BEGIN
    SELECT s.store_name, COUNT(DISTINCT o.order_id) AS orders,
           ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS revenue,
           ROUND(SUM(oi.quantity*(oi.unit_price*(1-oi.discount_pct/100)-p.cost_price)),2) AS profit
    FROM orders o
    JOIN stores s      ON s.store_id = o.store_id
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p    ON p.product_id = oi.product_id
    WHERE o.order_status='Delivered' AND YEAR(o.order_date)=p_year AND MONTH(o.order_date)=p_month
    GROUP BY s.store_id, s.store_name ORDER BY revenue DESC;
END //

-- 2) Products at or below reorder level (one store, or all stores when NULL)
CREATE PROCEDURE sp_restock_alert(IN p_store_id INT)
BEGIN
    SELECT s.store_name, pr.product_name, i.quantity_on_hand, i.reorder_level,
           (i.reorder_level*2 - i.quantity_on_hand) AS suggested_order_qty
    FROM inventory i
    JOIN stores s    ON s.store_id = i.store_id
    JOIN products pr ON pr.product_id = i.product_id
    WHERE i.quantity_on_hand <= i.reorder_level AND (p_store_id IS NULL OR i.store_id = p_store_id)
    ORDER BY i.quantity_on_hand - i.reorder_level, s.store_name;
END //

-- 3) Employee sales performance for a year
CREATE PROCEDURE sp_employee_performance(IN p_year INT)
BEGIN
    SELECT e.employee_name, e.role, s.store_name, COUNT(DISTINCT o.order_id) AS orders_handled,
           ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)),2) AS revenue,
           RANK() OVER (ORDER BY SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct/100)) DESC) AS revenue_rank
    FROM employees e
    JOIN stores s       ON s.store_id = e.store_id
    JOIN orders o       ON o.employee_id = e.employee_id
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status='Delivered' AND YEAR(o.order_date)=p_year
    GROUP BY e.employee_id, e.employee_name, e.role, s.store_name
    ORDER BY revenue_rank LIMIT 20;
END //

DELIMITER ;

-- Usage
CALL sp_monthly_sales_report(2025, 10);
CALL sp_restock_alert(1);
CALL sp_employee_performance(2025);
