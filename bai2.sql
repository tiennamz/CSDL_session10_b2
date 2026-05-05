USE sql_session10;


CREATE TABLE Patients (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100),
    Phone VARCHAR(20),
    Age INT,
    Address VARCHAR(255)
);


DELIMITER //
CREATE PROCEDURE SeedPatients()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 500000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (CONCAT('Patient ', i), CONCAT('090', i), FLOOR(RAND()*100), 'Ho Chi Minh City');
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;


CALL SeedPatients();

EXPLAIN ANALYZE SELECT 
	Patient_ID,
    Full_Name,
    Phone,
    Age,
    Address
FROM Patients
WHERE Phone = '0907';

-- trc khi tạo index: '-> Filter: (patients.Phone = \'0907\')  (cost=4313 rows=4257) (actual time=0.118..33.8 rows=1 loops=1)\n    -> Table scan on Patients  (cost=4313 rows=42568) (actual time=0.11..27.7 rows=42562 loops=1)\n'


CREATE INDEX patient_idx
ON Patients(Phone);

-- sau khi tạo index: '-> Index lookup on Patients using patient_idx (Phone=\'0907\')  (cost=0.35 rows=1) (actual time=0.0508..0.053 rows=1 loops=1)\n'

-- Tổng hợp báo cáo:
	-- Trước khi có Index: Cột type trong EXPLAIN sẽ hiển thị là ALL. Database phải thực hiện Full Table Scan, tức là đọc lần lượt qua tất cả 500.000 dòng từ ổ cứng lên RAM để so sánh xem dòng nào có số điện thoại khớp
	-- Sau khi có Index: Cột type chuyển thành ref và sử dụng idx_phone. Database tạo ra một cấu trúc dữ liệu riêng (thường là B-Tree). Thay vì quét 500.000 dòng, nó chỉ cần duyệt dọc theo cây B-Tree mất khoảng 3-4 thao 
    -- tác nhảy node là tìm ra đích xác vị trí dữ liệu.


