-- Task 7b: Predictive insights in SQL
-- Data ends 2025-12-31, so forecasts are for Jan-Mar 2026.
USE enterprise_bi_db;

-- P1. 3-month moving average of monthly revenue
WITH m AS (
  SELECT DATE_FORMAT(order_date,'%Y-%m') ym, SUM(revenue) revenue
  FROM vw_sales_fact WHERE order_status='Delivered' GROUP BY ym)
SELECT ym, ROUND(revenue/1e6,2) AS revenue_m,
       ROUND(AVG(revenue) OVER (ORDER BY ym ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)/1e6,2) AS moving_avg_3m
FROM m ORDER BY ym;

-- P2. Linear-trend forecast of monthly revenue (least-squares line, next 3 months)
WITH m AS (
  SELECT ROW_NUMBER() OVER (ORDER BY DATE_FORMAT(order_date,'%Y-%m')) AS t, SUM(revenue) AS y
  FROM vw_sales_fact WHERE order_status='Delivered' GROUP BY DATE_FORMAT(order_date,'%Y-%m')),
fit AS (
  SELECT COUNT(*) n, SUM(t) st, SUM(y) sy, SUM(t*y) sty, SUM(t*t) stt, MAX(t) last_t FROM m),
coef AS (
  SELECT (n*sty - st*sy)/(n*stt - st*st) AS slope, last_t,
         (sy - (n*sty - st*sy)/(n*stt - st*st)*st)/n AS intercept FROM fit)
SELECT '2026-01' AS forecast_month, ROUND((intercept+slope*(last_t+1))/1e6,2) AS forecast_revenue_m FROM coef
UNION ALL SELECT '2026-02', ROUND((intercept+slope*(last_t+2))/1e6,2) FROM coef
UNION ALL SELECT '2026-03', ROUND((intercept+slope*(last_t+3))/1e6,2) FROM coef;

-- P3. Seasonal forecast: same month last year x 2025 growth rate (captures seasonality)
WITH y AS (
  SELECT YEAR(order_date) yr, MONTH(order_date) mo, SUM(revenue) revenue
  FROM vw_sales_fact WHERE order_status='Delivered' GROUP BY yr, mo),
growth AS (
  SELECT (SELECT SUM(revenue) FROM y WHERE yr=2025)/(SELECT SUM(revenue) FROM y WHERE yr=2024) AS g)
SELECT CONCAT('2026-', LPAD(y.mo,2,'0')) AS forecast_month,
       ROUND(y.revenue*g.g/1e6,2) AS seasonal_forecast_m
FROM y, growth g WHERE y.yr=2025 AND y.mo<=3 ORDER BY y.mo;

-- P4. Churn risk: customers with no delivered order in 90+ days (as of 2025-12-31), top 20 by value
SELECT customer_id, customer_name, city, segment, delivered_orders, lifetime_value, last_order_date,
       DATEDIFF('2025-12-31', last_order_date) AS days_inactive,
       CASE WHEN DATEDIFF('2025-12-31', last_order_date) > 180 THEN 'High risk'
            WHEN DATEDIFF('2025-12-31', last_order_date) > 90  THEN 'Medium risk'
            ELSE 'Active' END AS churn_risk
FROM vw_customer_summary
WHERE delivered_orders > 0 AND DATEDIFF('2025-12-31', last_order_date) > 90
ORDER BY lifetime_value DESC LIMIT 20;

-- P5. Churn risk summary and value at stake
SELECT CASE WHEN DATEDIFF('2025-12-31', last_order_date) > 180 THEN 'High risk'
            WHEN DATEDIFF('2025-12-31', last_order_date) > 90  THEN 'Medium risk'
            ELSE 'Active' END AS churn_risk,
       COUNT(*) AS customers, ROUND(SUM(lifetime_value)/1e6,1) AS lifetime_value_m
FROM vw_customer_summary WHERE delivered_orders > 0 GROUP BY churn_risk;

-- P6. Stock-out prediction: days of stock left at the last-90-day sales rate
WITH rate AS (
  SELECT store_id, product_id, SUM(quantity)/90 AS units_per_day
  FROM vw_sales_fact
  WHERE order_status='Delivered' AND order_date > DATE_SUB('2025-12-31', INTERVAL 90 DAY)
  GROUP BY store_id, product_id)
SELECT s.store_name, d.product_name, i.quantity_on_hand,
       ROUND(r.units_per_day,2) AS units_per_day,
       ROUND(i.quantity_on_hand/r.units_per_day,1) AS days_of_stock_left
FROM vw_inventory_status i
JOIN rate r ON r.store_id=i.store_id AND r.product_id=i.product_id
JOIN stores s ON s.store_id=i.store_id JOIN vw_dim_product d ON d.product_id=i.product_id
WHERE i.quantity_on_hand/r.units_per_day < 14
ORDER BY days_of_stock_left LIMIT 15;
