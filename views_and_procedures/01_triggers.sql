-- Task 3: Triggers
USE enterprise_bi_db;

-- Audit table for price changes
CREATE TABLE IF NOT EXISTS price_audit (
    audit_id   INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_price  DECIMAL(10,2) NOT NULL,
    new_price  DECIMAL(10,2) NOT NULL,
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DROP TRIGGER IF EXISTS trg_check_stock;
DROP TRIGGER IF EXISTS trg_reduce_inventory;
DROP TRIGGER IF EXISTS trg_log_price_change;

DELIMITER //

-- 1) Block an order line when the store does not have enough stock
CREATE TRIGGER trg_check_stock BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_store INT; DECLARE v_stock INT;
    SELECT store_id INTO v_store FROM orders WHERE order_id = NEW.order_id;
    SELECT quantity_on_hand INTO v_stock FROM inventory
     WHERE store_id = v_store AND product_id = NEW.product_id;
    IF v_stock IS NULL OR v_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock for this product at this store';
    END IF;
END //

-- 2) Reduce inventory after an order line is inserted
CREATE TRIGGER trg_reduce_inventory AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE inventory i JOIN orders o ON o.store_id = i.store_id
       SET i.quantity_on_hand = i.quantity_on_hand - NEW.quantity
     WHERE o.order_id = NEW.order_id AND i.product_id = NEW.product_id;
END //

-- 3) Log every product price change
CREATE TRIGGER trg_log_price_change BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    IF OLD.unit_price <> NEW.unit_price THEN
        INSERT INTO price_audit (product_id, old_price, new_price) VALUES (OLD.product_id, OLD.unit_price, NEW.unit_price);
    END IF;
END //

DELIMITER ;
