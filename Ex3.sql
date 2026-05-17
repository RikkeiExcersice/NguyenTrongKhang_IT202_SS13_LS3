DROP TRIGGER IF EXISTS Before_Medicine_Update;
DELIMITER //

CREATE TRIGGER Before_Medicine_Update
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    DECLARE diff DECIMAL(15, 2);
    DECLARE type_log VARCHAR(20);
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;	
    IF OLD.price <> NEW.price THEN
        IF NEW.price > OLD.price THEN
            SET type_log = 'TĂNG GIÁ';
            SET diff = NEW.price - OLD.price;
        ELSE
            SET type_log = 'GIẢM GIÁ';
            SET diff = OLD.price - NEW.price;
        END IF;
        INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, type_log, diff);
        
    END IF;
END //

DELIMITER ;