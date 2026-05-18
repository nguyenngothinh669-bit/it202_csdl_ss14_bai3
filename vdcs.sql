CREATE TABLE IF NOT EXISTS Medicines (
	medicine_id INT PRIMARY KEY , 
    name VARCHAR(100) NOT NULL ,
    stock INT NOT NULL ,
    price DECIMAL(18,2) NOT NULL 
); 

CREATE TABLE IF NOT EXISTS Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL
);

TRUNCATE TABLE Medicines;
TRUNCATE TABLE Patient_Invoices;

INSERT INTO Medicines (medicine_id, name, stock, price) VALUES 
(101, 'Paracetamol 500mg', 5, 2000.00),
(102, 'Amoxicillin 250mg', 50, 5000.00);

INSERT INTO Patient_Invoices (patient_id, total_due) VALUES 
(1, 300000.00),
(2, 0.00); 

DROP PROCEDURE IF EXISTS DispenseMedicine ;  

DELIMITER //
CREATE PROCEDURE DispenseMedicine (
	IN p_patient_id INT ,
    IN p_medicine_id INT ,
    IN p_quantity INT ,
    OUT p_status_message VARCHAR(255) 
) 
BEGIN 
	DECLARE v_stock INT ;
    DECLARE v_price DECIMAL(18,2) ; 
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN 
		ROLLBACK ; 
        SET p_status_message = 'Lỗi: Hệ thống gặp sự cố đột ngột!';
	END ; 
    
    START TRANSACTION ; 
    
    SELECT stock,price INTO v_stock,v_price 
    FROM Medicines 
    WHERE medicine_id = p_medicine_id ; 
    
    IF v_stock IS NULL THEN 
		ROLLBACK ; 
        SET p_status_message = 'Lỗi: Mã thuốc không tồn tại!'; 
	ELSEIF v_stock < p_quantity THEN 
		ROLLBACK ; 
		SET p_status_message = 'Lỗi: Số lượng tồn kho không đủ!';
	ELSE 
		UPDATE Medicines 
		SET stock= stock - p_quantity 
		WHERE medicine_id = P_medicine_id ; 
	
		UPDATE Patient_Invoices
        SET total_due = total_due + (p_quantity * v_price) 
        WHERE patient_id = p_patient_id ; 
        
        COMMIT ; 
        SET p_status_message = 'Đã cấp phát thành công!';
    END IF ; 
END //  
DELIMITER ; 

SET @response_msg = '';
CALL DispenseMedicine(1, 101, 3, @response_msg);
SELECT @response_msg AS 'Ket_Qua_Giao_Dich';

SELECT * FROM Medicines WHERE medicine_id = 101;
SELECT * FROM Patient_Invoices WHERE patient_id = 1;

-- Chặn và thông báo lỗi (Vượt quá tồn kho thực tế)
SET @response_msg = '';
CALL DispenseMedicine(1, 101, 10, @response_msg);
SELECT @response_msg AS 'Ket_Qua_Giao_Dich';

SELECT * FROM Medicines WHERE medicine_id = 101;
SELECT * FROM Patient_Invoices WHERE patient_id = 1;