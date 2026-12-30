# Project Workflow

1. **Design (Task 1):** model the business as 9 normalized tables; draw the ER diagram (MySQL Workbench reverse engineering).
2. **Data (Task 2):** generate a synthetic dataset with Python (`data/generate_data.py`, fixed seed) with seasonal peaks, growth, delivery delays and stock levels; load it with `LOAD DATA LOCAL INFILE`.
3. **Optimize (Tasks 2–3):** run `EXPLAIN` before and after adding composite indexes.
4. **Advanced SQL (Task 3):** triggers for stock control and price audit; stored procedures for reports.
5. **KPIs (Task 4):** 13 queries in `queries/01_kpi_queries.sql`.
6. **Analytical reports (Task 5):** 17 queries in `queries/02_analytical_reports.sql` across sales, customers (including RFM) and operations.
7. **BI integration (Task 6):** five views feed Power BI over the MySQL connector. Star schema with a `Calendar` table, DAX measures, and a three-page dashboard (Sales, Customers, Operations). File: `powerbi/enterprise_bi_dashboard.pbix`.
8. **Automation and prediction (Task 7):** monthly report procedure with a scheduled event; moving average, linear and seasonal forecasts, churn-risk flags and stock-out prediction in `queries/03_predictive_insights.sql`.
9. **Documentation (Task 8):** this folder plus `insights/business_insights.md`.

## Definitions
Revenue = quantity × unit_price × (1 − discount_pct / 100), counting `Delivered` orders only. Profit = revenue − quantity × cost_price.

## Run order
See the README.
