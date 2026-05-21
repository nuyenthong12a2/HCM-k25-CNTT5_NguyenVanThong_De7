CREATE DATABASE IF NOT EXISTS LogisticsManagement;
USE LogisticsManagement;

--  Bảng Shippers 
CREATE TABLE Shippers (
    driver_id INT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    license_type VARCHAR(50) NOT NULL,
    rating DECIMAL(3, 1) DEFAULT 5.0 CHECK (rating >= 0.0 AND rating <= 5.0)
);

--  Bảng Vehicle_Details 
CREATE TABLE Vehicle_Details (
    vehicle_id INT PRIMARY KEY,
    driver_id INT,
    license_plate VARCHAR(50) NOT NULL UNIQUE,
    vehicle_type VARCHAR(50) NOT NULL CHECK (vehicle_type IN ('Truck', 'Motorbike', 'Container')),
    max_payload DECIMAL(10, 2) NOT NULL CHECK (max_payload > 0),
    FOREIGN KEY (driver_id) REFERENCES Shippers(driver_id) ON DELETE CASCADE
);

-- Bảng Shipments 
CREATE TABLE Shipments (
    shipment_id INT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    actual_weight DECIMAL(10, 2) NOT NULL CHECK (actual_weight > 0),
    shipment_value DECIMAL(15, 2) NOT NULL CHECK (shipment_value > 0),
    shipment_status VARCHAR(50) NOT NULL CHECK (shipment_status IN ('In Transit', 'Delivered', 'Returned'))
);

--  Bảng Delivery_Orders
CREATE TABLE Delivery_Orders (
    order_id INT PRIMARY KEY,
    shipment_id INT NOT NULL,
    driver_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    assigned_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    shipping_fee DECIMAL(12, 2) NOT NULL CHECK (shipping_fee > 0),
    order_status VARCHAR(50) NOT NULL CHECK (order_status IN ('Pending', 'Processing', 'Finished', 'Cancelled')),
    FOREIGN KEY (shipment_id) REFERENCES Shipments(shipment_id),
    FOREIGN KEY (driver_id) REFERENCES Shippers(driver_id),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicle_Details(vehicle_id)
);

-- Bảng Delivery_Log 
CREATE TABLE Delivery_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    current_location VARCHAR(255) NOT NULL,
    log_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    note TEXT,
    FOREIGN KEY (order_id) REFERENCES Delivery_Orders(order_id) ON DELETE CASCADE
);


INSERT INTO Shippers VALUES
(1, 'Nguyen Van An', '0901234567', 'C', 4.8),
(2, 'Tran Thi Binh', '0912345678', 'A2', 5.0), 
(3, 'Le Hoang Nam', '0983456789', 'FC', 4.2),
(4, 'Pham Minh Duc', '0354567890', 'B2', 4.9), 
(5, 'Hoang Quoc Viet', '0775678901', 'C', 4.7);

SELECT * FROM Shippers ;
 
INSERT INTO Vehicle_Details VALUES
(101, 1, '29C-123.45', 'Truck', 3500), 
(102, 2, '59A-888.88', 'Motorbike', 500),
(103, 3, '15R-999.99', 'Container', 32000),
(104, 4, '30F-111.22', 'Truck', 1500),
(105, 5, '43C-444.55', 'Truck', 5000);

 SELECT * FROM  Vehicle_Details;
 
INSERT INTO Shipments VALUES
(5001, 'Smart TV Samsung 55 inch', 25.5, 15000000, 'In Transit'),
(5002, 'Laptop Dell XPS', 2.0, 35000000, 'Delivered'),
(5003, 'Máy nén khí công nghiệp', 450.0, 120000000, 'In Transit'),
(5004, 'Thùng trái cây nhập khẩu', 115.0, 2500000, 'Returned'),
(5005, 'Máy giặt LG Inverter', 70.0, 9500000, 'In Transit');

SELECT * FROM Shipments;
 
INSERT INTO Delivery_Orders (order_id, shipment_id, driver_id, vehicle_id, assigned_time, shipping_fee, order_status) VALUES
(9001, 5001, 1, 101, '2024-05-20 08:00:00', 2000000, 'Processing'),
(9002, 5002, 2, 102, '2024-05-20 09:30:00', 3500000, 'Finished'),
(9003, 5003, 3, 103, '2024-05-20 10:15:00', 2500000, 'Processing'),
(9004, 5004, 5, 105, '2024-05-21 07:00:00', 1500000, 'Finished'), 
(9005, 5005, 4, 104, '2024-05-21 08:45:00', 2500000, 'Pending');

SELECT * FROM Delivery_Orders;

INSERT INTO Delivery_Log (log_id, order_id, current_location, log_time, note) VALUES
(1, 9001, 'Kho tổng (Hà Nội)', '2024-05-20 08:15:00', 'Rời kho'),
(2, 9001, 'Trạm thu phí Phủ Lý', '2024-05-20 10:00:00', 'Đang giao'),
(3, 9002, 'Quận 1, TP.HCM', '2024-05-20 10:30:00', 'Đã đến điểm đích'),
(4, 9003, 'Cảng Hải Phòng', '2024-05-21 11:00:00', 'Rời kho'),
(5, 9004, 'Kho hoàn hàng (Đà Nẵng)', '2024-05-21 14:00:00', 'Đã nhập kho trả hàng');

SELECT * FROM Delivery_Log;

-- Câu 2 : Tăng phí vận chuyển thêm 10% cho đơn Finished và hàng > 100kg
UPDATE Delivery_Orders d 
JOIN Shipments s ON d.shipment_id = s.shipment_id 
SET d.shipping_fee = d.shipping_fee * 1.1 
WHERE d.order_status = 'Finished' AND s.actual_weight > 100;

-- Câu 3 2: Xóa các bản ghi trong nhật ký có thời điểm ghi nhận trước ngày 2024-05-21

DELETE FROM Delivery_Log 
WHERE log_time < '2024-05-21 00:00:00';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN 

-- Câu 1: Phương tiện có tải trọng > 5000kg hoặc thuộc loại 'Container'
SELECT license_plate, vehicle_type, max_payload 
FROM Vehicle_Details 
WHERE max_payload > 5000 OR vehicle_type = 'Container';

-- Câu 2: Tài xế có Rating từ 4.5 đến 5.0 và số điện thoại bắt đầu bằng '090'
SELECT full_name, phone_number 
FROM Shippers 
WHERE (rating BETWEEN 4.5 AND 5.0) AND phone_number LIKE '090%';

-- Câu 3: Danh sách vận đơn ở trang thứ 2 (mỗi trang 2 bản ghi, giảm dần theo Shipment Value)
SELECT * FROM Shipments 
ORDER BY shipment_value DESC 
LIMIT 2 OFFSET 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO 

-- Câu 1: Hiển thị thông tin tổng hợp của đơn hàng
SELECT 
    s.full_name AS driver_name, 
    d.shipment_id, 
    sh.product_name, 
    d.shipping_fee, 
    d.assigned_time 
FROM Delivery_Orders d 
JOIN Shippers s ON d.driver_id = s.driver_id 
JOIN Shipments sh ON d.shipment_id = sh.shipment_id;

-- Câu 2: Tính tổng phí vận chuyển của mỗi tài xế (chỉ lấy người có tổng phí > 3.000.000 VNĐ)
SELECT driver_id, SUM(shipping_fee) AS total_fee 
FROM Delivery_Orders 
GROUP BY driver_id 
HAVING total_fee > 3000000;

-- Câu 3: Tìm thông tin tài xế có điểm đánh giá (rating) cao nhất
SELECT * FROM Shippers 
WHERE rating = (SELECT MAX(rating) FROM Shippers);


-- PHẦN 4:

-- Câu 1: Tạo Composite Index tên idx_shipment_status_value trên bảng Shipments
CREATE INDEX idx_shipment_status_value ON Shipments (shipment_status, shipment_value);

-- Câu 2: Tạo View thống kê hiệu suất tài xế (Giữ lại cả tài xế chưa đi đơn)
CREATE OR REPLACE VIEW vw_driver_performance AS
SELECT 
    s.full_name, 
    COUNT(d.order_id) AS total_orders, 
    IFNULL(SUM(d.shipping_fee), 0) AS total_revenue
FROM Shippers s 
LEFT JOIN Delivery_Orders d ON s.driver_id = d.driver_id AND d.order_status != 'Cancelled'
GROUP BY s.driver_id, s.full_name;

-- PHẦN 5: TRIGGER 

DELIMITER $$

-- Câu 1: Tự động ghi nhật ký khi trạng thái đơn hàng chuyển sang 'Finished'
CREATE TRIGGER trg_after_delivery_finish 
AFTER UPDATE ON Delivery_Orders
FOR EACH ROW 
BEGIN
    IF NEW.order_status = 'Finished' AND OLD.order_status != 'Finished' THEN
        INSERT INTO Delivery_Log (order_id, current_location, note) 
        VALUES (NEW.order_id, 'Destination Point', 'Delivery Completed Successfully');
    END IF;
END$$

-- Câu 2: Tự động cộng thêm 0.1 điểm rating cho tài xế (Tối đa 5.0) khi đơn hàng 'Finished'
CREATE TRIGGER trg_update_driver_rating 
AFTER UPDATE ON Delivery_Orders
FOR EACH ROW 
BEGIN
    IF NEW.order_status = 'Finished' AND OLD.order_status != 'Finished' THEN
        UPDATE Shippers 
        SET rating = LEAST(rating + 0.1, 5.0) 
        WHERE driver_id = NEW.driver_id;
    END IF;
END$$

DELIMITER ;

-- PHẦN 6: 

DELIMITER $$

-- Câu 1: Kiểm tra trạng thái tải trọng (Xử lý đủ 3 trường hợp Overloaded, Fully Loaded, Safe)
CREATE PROCEDURE sp_check_payload_status(IN p_order_id INT, OUT p_msg VARCHAR(50))
BEGIN
    DECLARE v_weight DECIMAL(10,2); 
    DECLARE v_max_payload DECIMAL(10,2);
    
    SELECT s.actual_weight, v.max_payload 
    INTO v_weight, v_max_payload 
    FROM Delivery_Orders d 
    JOIN Shipments s ON d.shipment_id = s.shipment_id 
    JOIN Vehicle_Details v ON d.vehicle_id = v.vehicle_id 
    WHERE d.order_id = p_order_id;
    
    IF v_weight > v_max_payload THEN
        SET p_msg = 'Overloaded';
    ELSEIF v_weight = v_max_payload THEN
        SET p_msg = 'Fully Loaded';
    ELSE
        SET p_msg = 'Safe';
    END IF;
END$$

-- Câu 2: Đổi tài xế giao hàng 
CREATE PROCEDURE sp_reassign_driver(IN p_order_id INT, IN p_new_driver_id INT)
BEGIN
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN 
        ROLLBACK; 
    END;
    
    START TRANSACTION;
 
        UPDATE Delivery_Orders 
        SET driver_id = p_new_driver_id 
        WHERE order_id = p_order_id;
    COMMIT;
END$$

DELIMITER ;