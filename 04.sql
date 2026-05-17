CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(10,2) NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TRIGGER IF EXISTS PreventInvalidMedicinePrice;
DROP TRIGGER IF EXISTS LogMedicinePriceChanges;

DELIMITER //

CREATE TRIGGER PreventInvalidMedicinePrice
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;
END //

CREATE TRIGGER LogMedicinePriceChanges
AFTER UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF OLD.price <> NEW.price THEN

        INSERT INTO Price_Changes_Log (
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES (
            OLD.medicine_id,
            OLD.price,
            NEW.price,

            CASE
                WHEN NEW.price > OLD.price THEN 'TANG GIA'
                ELSE 'GIAM GIA'
            END,

            ABS(NEW.price - OLD.price)
        );

    END IF;

END //

DELIMITER ;

UPDATE Medicines
SET price = price + 10000
WHERE medicine_id = 1;

UPDATE Medicines
SET price = price - 5000
WHERE medicine_id = 1;

UPDATE Medicines
SET stock_quantity = stock_quantity + 10
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;

SELECT * FROM Price_Changes_Log;