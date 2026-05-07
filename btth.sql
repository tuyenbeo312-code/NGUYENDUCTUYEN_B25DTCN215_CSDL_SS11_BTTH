USE RikkeiClinicDB;

/*
1. I/O
Input
	p_patient_id → mã bệnh nhân
	p_medicine_id → mã thuốc
	p_quantity → số lượng kê
	p_discount_code → mã giảm giá (có thể NULL)
Output
	Thông báo trạng thái
*/
/*
2. Luồng xử lý
	B1: Lấy giá + tồn kho của thuốc -> lưu vào biến
	B2: Kiểm tra nếu quantity > stock
	-> báo lỗi, dừng
	B3: Tính tiền = quantity * price
	B4: Nếu code = 'NV-RIKKEI' → giảm 50%
	B5: Trừ kho
	B6: Cộng tiền vào Patient_Invoices
	B7: Trả thông báo thành công

*/
DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(50)
)
BEGIN
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_stock INT;
    DECLARE v_total DECIMAL(18,2);
    DECLARE v_final DECIMAL(18,2);

    -- Lấy giá và tồn kho
    SELECT price, stock INTO v_price, v_stock
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- CHECK: hết hàng
    IF p_quantity > v_stock THEN
        SELECT 'That bai: Kho khong du thuoc' AS message;

    ELSE
        -- Tính tiền
        SET v_total = p_quantity * v_price;

        -- Giảm giá
        IF p_discount_code = 'NV-RIKKEI' THEN
            SET v_final = v_total * 0.5;
        ELSE
            SET v_final = v_total;
        END IF;

        -- Trừ kho
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Cộng công nợ
        UPDATE Patient_Invoices
        SET total_due = total_due + v_final
        WHERE patient_id = p_patient_id;

        -- Thành công
        SELECT 'Thanh cong: Da xu ly don thuoc' AS message;
    END IF;

END //

DELIMITER ;

-- (1) Bình thường
CALL ProcessPrescription(1, 1, 2, NULL);

-- (2) Có mã giảm giá
CALL ProcessPrescription(1, 1, 2, 'NV-RIKKEI');

-- (3) Hết hàng
CALL ProcessPrescription(1, 2, 10, NULL);

    

    