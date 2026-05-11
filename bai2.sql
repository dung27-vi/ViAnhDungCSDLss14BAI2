CREATE DATABASE ss14bai2;
USE ss14bai2;

-- 1. Xóa thủ tục TransferBed cũ nếu đã tồn tại
DROP PROCEDURE IF EXISTS TransferBed;

-- 2. Tạo lại thủ tục TransferBed mới an toàn hơn
DELIMITER $$

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT, 
    IN p_new_bed_id INT
)
BEGIN
    -- Khai báo cơ chế bắt lỗi: Bất cứ khi nào có lỗi SQL (SQLEXCEPTION), tự động ROLLBACK
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        -- Có thể đưa ra thông báo lỗi để ứng dụng Backend biết xử lý
        RESIGNAL SET MESSAGE_TEXT = 'Lỗi hệ thống trong quá trình chuyển giường: Đã hoàn tác giao dịch.';
    END;

    -- Bắt đầu khối giao dịch
    START TRANSACTION;

    -- Thao tác 1: Giải phóng giường cũ (Cập nhật patient_id thành NULL cho giường hiện tại của bệnh nhân)
    UPDATE Beds 
    SET patient_id = NULL 
    WHERE patient_id = p_patient_id;

    -- Thao tác 2: Gán giường mới (Cập nhật patient_id cho giường mới được chỉ định)
    UPDATE Beds 
    SET patient_id = p_patient_id 
    WHERE bed_id = p_new_bed_id;

    -- Xác nhận lưu vĩnh viễn nếu cả 2 lệnh UPDATE trên đều chạy trót lọt
    COMMIT;
    
END 

$$ DELIMITER ;