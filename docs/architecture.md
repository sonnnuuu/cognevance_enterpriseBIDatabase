# Database Architecture

## Overview
A retail-chain database (`enterprise_bi_db`) with 9 normalized tables, about 200,000 rows covering 2023–2025: 20 stores in 14 cities, 304 products in 8 categories, 5,000 customers, 55,572 orders and 115,146 order lines. The data is synthetic.

![ER diagram](er_diagram.png)

## Tables
| Table | Purpose | Key columns |
|---|---|---|
| categories | Product categories | category_id (PK) |
| products | Catalogue with price and cost | product_id (PK), category_id (FK) |
| stores | Store locations and region | store_id (PK) |
| employees | Staff by store | employee_id (PK), store_id (FK) |
| customers | Customer profile and segment | customer_id (PK) |
| orders | Order header | order_id (PK), customer_id, store_id, employee_id (FK) |
| order_items | Order lines | order_item_id (PK), order_id, product_id (FK) |
| inventory | Stock per store and product | (store_id, product_id) composite PK |
| shipments | Delivery for online orders | shipment_id (PK), order_id (FK, UNIQUE) |

## Relationships
- categories 1 : N products
- stores 1 : N employees; stores 1 : N orders; stores 1 : N inventory
- customers 1 : N orders; employees 1 : N orders
- orders 1 : N order_items; products 1 : N order_items; products 1 : N inventory
- orders 1 : 0..1 shipments (only online, non-cancelled orders are shipped)

## Normalization (3NF)
- **1NF:** every column holds a single value and every table has a primary key.
- **2NF:** in `inventory` (composite key), quantity, reorder level and restock date depend on both the store and the product.
- **3NF:** no transitive dependencies. Category names live only in `categories`, store details only in `stores`, and customer details only in `customers`, so orders hold keys instead of repeated text.

## Performance
Tested with `EXPLAIN` on "one month of sales by store". Before indexing: full scan of `orders` (type ALL, about 55,600 rows). After `idx_orders_date_store (order_date, store_id)`: range scan, about 2,670 rows. Other indexes: `idx_orders_status`, `idx_items_product`, `idx_shipments_carrier`. See `screenshots/explain_before.png` and `explain_after.png`.

## Advanced SQL objects
| Type | Name | What it does |
|---|---|---|
| Trigger | trg_check_stock | Blocks an order line when the store has too little stock |
| Trigger | trg_reduce_inventory | Reduces stock after an order line is inserted |
| Trigger | trg_log_price_change | Logs price changes to `price_audit` |
| Procedure | sp_monthly_sales_report | Monthly sales by store |
| Procedure | sp_restock_alert | Products at or below reorder level |
| Procedure | sp_employee_performance | Top 20 employees by revenue for a year |
| Procedure | sp_generate_monthly_report | Writes a month's summary to `monthly_report_log` |
| Event | ev_monthly_report | Runs on the 1st of each month and reports on the previous month |
| Views | vw_sales_fact, vw_dim_product, vw_inventory_status, vw_shipment_performance, vw_customer_summary | Power BI ready data layer |

The event scheduler must be on (`SET GLOBAL event_scheduler = ON;`) and is reset when MySQL restarts.
