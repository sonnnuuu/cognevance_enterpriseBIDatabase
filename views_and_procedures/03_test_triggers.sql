-- Tests for the triggers (take screenshots of each result)
USE enterprise_bi_db;

-- 1) Stock before
SELECT quantity_on_hand FROM inventory WHERE store_id=1 AND product_id=5;

-- 2) Place a valid order line -> stock should drop by 2
INSERT INTO orders VALUES (900001,1,1,2,'2026-01-05','In-Store','Delivered','UPI');
INSERT INTO order_items VALUES (900001,900001,5,2,100,0);
SELECT quantity_on_hand FROM inventory WHERE store_id=1 AND product_id=5;

-- 3) Too large a quantity -> must fail with "Insufficient stock"
INSERT INTO order_items VALUES (900002,900001,5,9999,100,0);

-- 4) Price change is logged
UPDATE products SET unit_price = unit_price + 50 WHERE product_id=1;
SELECT * FROM price_audit;

-- 5) Clean up the test data
UPDATE products SET unit_price = unit_price - 50 WHERE product_id=1;
DELETE FROM order_items WHERE order_item_id=900001;
DELETE FROM orders WHERE order_id=900001;
