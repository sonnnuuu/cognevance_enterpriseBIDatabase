USE enterprise_bi_db;
CREATE INDEX idx_orders_date_store ON orders(order_date, store_id);
CREATE INDEX idx_orders_status     ON orders(order_status);
CREATE INDEX idx_items_product     ON order_items(product_id);
CREATE INDEX idx_shipments_carrier ON shipments(carrier, delivery_date);
