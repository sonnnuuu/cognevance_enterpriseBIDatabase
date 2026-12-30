# Enterprise Business Intelligence Database System

**Cognevance Technologies – Data Analysis with SQL | Level 3 (Advanced)**

A complete SQL-based analytics and reporting system for a retail chain (20 stores, 304 products, 5,000 customers, 55,572 orders, 115,146 order lines, 2023–2025; synthetic data), integrated with Power BI.

## Contents
```
├── schema/                  tables, data load, indexes
├── views_and_procedures/    triggers, stored procedures, BI views, automated report event
├── queries/                 KPI queries, analytical reports, predictive insights
├── powerbi/                 enterprise_bi_dashboard.pbix (3-page dashboard)
├── reports/                 exported report outputs
├── insights/                business_insights.md
├── docs/                    architecture, workflow, ER diagram, presentation outline
├── screenshots/             EXPLAIN results, KPI results, dashboard pages
└── data/                    CSV files and generate_data.py
```

## Task coverage
| Task | Where |
|---|---|
| 1. Normalized database | `schema/01_create_tables.sql`, `docs/er_diagram.png`, `docs/architecture.md` |
| 2. Large dataset and performance | `data/`, `schema/02_load_data.sql`, `schema/03_indexes.sql`, EXPLAIN screenshots |
| 3. Indexes, triggers, procedures | `schema/03_indexes.sql`, `views_and_procedures/01_triggers.sql`, `02_stored_procedures.sql` |
| 4. KPI and dashboard queries | `queries/01_kpi_queries.sql` |
| 5. Analytical reports | `queries/02_analytical_reports.sql` |
| 6. BI tool integration | `views_and_procedures/04_bi_views.sql`, `powerbi/` |
| 7. Automated reports and predictive insights | `views_and_procedures/05_automated_reports.sql`, `queries/03_predictive_insights.sql` |
| 8. Documentation | `docs/`, `insights/`, this README |

## How to run (MySQL 8)
```bash
mysql -u root -p -e "SET GLOBAL local_infile=1;"
mysql --local-infile=1 -u root -p < schema/01_create_tables.sql      # drops and recreates enterprise_bi_db
mysql --local-infile=1 -u root -p < schema/02_load_data.sql          # run from the project root
mysql -u root -p enterprise_bi_db < schema/03_indexes.sql
mysql -u root -p enterprise_bi_db < views_and_procedures/04_bi_views.sql
mysql -u root -p enterprise_bi_db < views_and_procedures/01_triggers.sql
mysql -u root -p enterprise_bi_db < views_and_procedures/02_stored_procedures.sql
mysql -u root -p enterprise_bi_db < views_and_procedures/05_automated_reports.sql
```
Then run the files in `queries/`. `views_and_procedures/03_test_triggers.sql` is a manual test where one statement is expected to fail with "Insufficient stock". For Power BI, connect to `enterprise_bi_db` on localhost and refresh.

## Headline results
| Metric | Value |
|---|---|
| Delivered revenue 2023 → 2025 | ₹466M → ₹551M → ₹623M |
| Profit margin | about 21.4% |
| Electronics share of revenue | 77% (17% margin) |
| Oct–Nov share of 2025 revenue | 23.5% |
| Late deliveries | 14.2% (India Post 34.2%, BlueDart 7.1%) |
| Customers at high churn risk | 382 (₹113M lifetime value) |

Full findings and recommendations: `insights/business_insights.md`.

## Author
Sony Devarakonda
