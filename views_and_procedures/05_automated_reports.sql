-- Task 7a: Automated reports (stored procedure + scheduled event)
USE enterprise_bi_db;

CREATE TABLE IF NOT EXISTS monthly_report_log (
    report_id         INT AUTO_INCREMENT PRIMARY KEY,
    report_month      CHAR(7) NOT NULL UNIQUE,          -- e.g. 2025-10
    orders            INT NOT NULL,
    revenue           DECIMAL(14,2) NOT NULL,
    profit            DECIMAL(14,2) NOT NULL,
    avg_order_value   DECIMAL(10,2) NOT NULL,
    top_store         VARCHAR(80),
    top_category      VARCHAR(60),
    late_delivery_pct DECIMAL(5,2),
    generated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DROP PROCEDURE IF EXISTS sp_generate_monthly_report;
DROP EVENT IF EXISTS ev_monthly_report;
DELIMITER //

-- Builds (or rebuilds) one month's summary row
CREATE PROCEDURE sp_generate_monthly_report(IN p_year INT, IN p_month INT)
BEGIN
    DECLARE v_ym CHAR(7);
    DECLARE v_top_store VARCHAR(80);
    DECLARE v_top_cat VARCHAR(60);
    DECLARE v_late DECIMAL(5,2);
    SET v_ym = CONCAT(p_year, '-', LPAD(p_month, 2, '0'));

    SELECT s.store_name INTO v_top_store
    FROM vw_sales_fact f JOIN stores s ON s.store_id=f.store_id
    WHERE f.order_status='Delivered' AND YEAR(f.order_date)=p_year AND MONTH(f.order_date)=p_month
    GROUP BY s.store_id, s.store_name ORDER BY SUM(f.revenue) DESC LIMIT 1;

    SELECT d.category_name INTO v_top_cat
    FROM vw_sales_fact f JOIN vw_dim_product d ON d.product_id=f.product_id
    WHERE f.order_status='Delivered' AND YEAR(f.order_date)=p_year AND MONTH(f.order_date)=p_month
    GROUP BY d.category_name ORDER BY SUM(f.revenue) DESC LIMIT 1;

    SELECT ROUND(100*AVG(is_late),2) INTO v_late
    FROM vw_shipment_performance
    WHERE YEAR(ship_date)=p_year AND MONTH(ship_date)=p_month;

    REPLACE INTO monthly_report_log
        (report_month, orders, revenue, profit, avg_order_value, top_store, top_category, late_delivery_pct)
    SELECT v_ym, COUNT(DISTINCT order_id), ROUND(SUM(revenue),2), ROUND(SUM(profit),2),
           ROUND(SUM(revenue)/COUNT(DISTINCT order_id),2), v_top_store, v_top_cat, v_late
    FROM vw_sales_fact
    WHERE order_status='Delivered' AND YEAR(order_date)=p_year AND MONTH(order_date)=p_month;
END //

-- Runs on the 1st of every month and reports on the previous month
CREATE EVENT ev_monthly_report
ON SCHEDULE EVERY 1 MONTH STARTS '2026-01-01 01:00:00'
DO
BEGIN
    DECLARE v_prev DATE;
    SET v_prev = DATE_SUB(CURDATE(), INTERVAL 1 MONTH);
    CALL sp_generate_monthly_report(YEAR(v_prev), MONTH(v_prev));
END //

DELIMITER ;

-- The scheduler must be on for the event to fire (needs admin rights)
SET GLOBAL event_scheduler = ON;

-- Generate sample months, then view the log
CALL sp_generate_monthly_report(2025,10);
CALL sp_generate_monthly_report(2025,11);
CALL sp_generate_monthly_report(2025,12);
SELECT * FROM monthly_report_log ORDER BY report_month;
SHOW EVENTS FROM enterprise_bi_db;
