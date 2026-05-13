CREATE DATABASE CarRentalManagement;
USE CarRentalManagement;

-- Tạo bảng
CREATE TABLE Vehicles (
	vehicle_id VARCHAR(5) PRIMARY KEY,
	vehicle_name VARCHAR(100) NOT NULL,
	vehicle_type VARCHAR(50) NOT NULL,
	daily_rate DECIMAL(18, 3) NOT NULL CHECK(daily_rate>0),
	status VARCHAR(25) DEFAULT 'Available' CHECK(status IN ('Available', 'Rented', 'Maintenance'))
);

CREATE TABLE Clients (
	client_id VARCHAR(5) PRIMARY KEY,
	full_name VARCHAR(50) NOT NULL,
	citizen_id VARCHAR(12) NOT NULL UNIQUE,
	phone_number VARCHAR(15) NOT NULL,
	register_date DATE DEFAULT (current_date())
);

CREATE TABLE Rentals (
	rental_id VARCHAR(5) PRIMARY KEY,
	client_id VARCHAR(5),
    FOREIGN KEY(client_id) REFERENCES Clients(client_id),
	vehicle_id VARCHAR(5),
    FOREIGN KEY(vehicle_id) REFERENCES Vehicles(vehicle_id),
	start_date DATE NOT NULL,
	expected_return_date DATE NOT NULL,
    total_amount DECIMAL(18, 3) NOT NULL CHECK(total_amount>=0),
	status VARCHAR(25) CHECK(status IN( 'Active', 'Completed', 'Cancelled')) DEFAULT 'Active'
);

CREATE TABLE Payments (
	payment_id VARCHAR(5) PRIMARY KEY,
	rental_id VARCHAR(5),
    FOREIGN KEY(rental_id) REFERENCES Rentals(rental_id),
	payment_date DATE DEFAULT (current_date()),
	amount DECIMAL(18, 3) NOT NULL CHECK(amount>0),
	method VARCHAR(20) CHECK(method IN ('Cash', 'Card', 'Transfer')) DEFAULT 'Cash'
);

CREATE TABLE Maintenance_Logs (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
	vehicle_id VARCHAR(5),
    FOREIGN KEY(vehicle_id) REFERENCES Vehicles(vehicle_id),
	description VARCHAR(255),
	maintenance_date DATE,
	cost DECIMAL(18, 3) NOT NULL CHECK(cost>0) DEFAULT 0
);

-- Chèn dữ liệu
INSERT INTO Vehicles(vehicle_id, vehicle_name, vehicle_type, daily_rate, status)
VALUES 
	('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
	('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
	('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
	('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
    ('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

INSERT INTO Clients(client_id, full_name, citizen_id, phone_number, register_date)
VALUES 
	('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
	('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
	('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
	('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
	('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');

INSERT INTO Rentals(rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, status)
VALUES 
	('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
	('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
	('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
	('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),    
	('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');
    
INSERT INTO Payments(payment_id, rental_id, payment_date, amount, method)
VALUES 
	('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
    ('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
    ('P003', 'R004', '2024-12-22', 1000000, 'Card'),
    ('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
	('P005', 'R005', '2026-01-05', 2000000, 'Cash');

INSERT INTO Maintenance_Logs(vehicle_id, description, maintenance_date, cost)
VALUES 
	('V004', 'Bao duong dong co', '2025-12-01', 1500000),
	('V001', 'Thay dau may', '2023-11-15', 300000),
	('V003', 'Kiem tra phanh', '2024-05-20', 700000),
	('V005', 'Ve sinh noi that', '2023-10-10', 200000),
	('V002', 'Sua dieu hoa', '2025-01-05', 900000);

UPDATE Vehicles
SET daily_rate = daily_rate * 1.1
WHERE vehicle_type = 'SUV';
SELECT * FROM Vehicles;

DELETE FROM Maintenance_Logs 
WHERE cost < 500000 AND maintenance_date < '2024-01-01';
SELECT * FROM Maintenance_Logs;

-- Phần 2
-- c1
SELECT * FROM Rentals
WHERE start_date BETWEEN '2025-01-01' AND '2025-03-31';

-- c2
SELECT full_name, phone_number FROM Clients
WHERE full_name LIKE 'Nguyen%' AND YEAR(register_date) < 2025;

-- c3
SELECT * FROM Payments
ORDER BY amount DESC
LIMIT 4 OFFSET 2;

-- Phần 3
-- c1
SELECT v.vehicle_name, v.vehicle_type, r.start_date, r.total_amount
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id; 

-- c2
SELECT c.client_id, c.full_name, SUM(p.amount) as paid_amount
FROM Clients c 
JOIN Rentals r ON r.client_id = c.client_id
JOIN Payments p ON p.rental_id = r.rental_id
GROUP BY c.client_id
HAVING paid_amount > 20000000;

-- c3
SELECT v.vehicle_type, COUNT(r.rental_id) as total_rentals
FROM Vehicles v
JOIN Rentals r ON r.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_type
ORDER BY total_rentals DESC
LIMIT 1;

-- Phần 4
-- c1
CREATE INDEX idx_rental_dates ON Rentals(start_date, expected_return_date);

-- c2
CREATE VIEW vw_vehicle_status_summary
AS 
SELECT v.vehicle_name, v.vehicle_type, COUNT(r.rental_id) as total_rentals, SUM(r.total_amount) as total_revenue
FROM Vehicles v
LEFT JOIN Rentals r ON r.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id;
SELECT * FROM vw_vehicle_status_summary; 

-- Phần 5
-- c1
DELIMITER //
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
	UPDATE Rentals
    SET status = 'Completed'
    WHERE rental_id = NEW.rental_id;
    
    UPDATE Vehicles
    SET status = 'Available'
    WHERE vehicle_id = (SELECT vehicle_id FROM Rentals WHERE rental_id = NEW.rental_id);
END //
DELIMITER ;

-- c2
DELIMITER //
CREATE TRIGGER trg_prevent_delete_active_client
BEFORE DELETE ON Clients
FOR EACH ROW
BEGIN
	DECLARE v_status varchar(25);
    SELECT status INTO v_status FROM Rentals WHERE client_id = OLD.client_id;
	IF v_status = 'Active' THEN
		signal sqlstate '45000'
        set message_text = 'Ko xóa khách hàng có đơn với trạng thái lày!';
	END IF;
END //
DELIMITER ;
DELETE FROM Clients WHERE client_id = 'C001';

-- Phân 6
-- c1
DELIMITER //
CREATE PROCEDURE sp_get_vehicle_availability(IN p_vehicle_id VARCHAR(10), OUT p_message VARCHAR(50))
BEGIN 
	DECLARE v_status varchar(25);
    DECLARE v_rental_id varchar(5);
    SELECT rental_id, status INTO v_rental_id, v_status FROM Rentals WHERE vehicle_id = p_vehicle_id;
    
    IF v_rental_id IS NOT NULL AND v_status = 'Active' THEN
		SET p_message = 'Busy';
	ELSEIF  v_rental_id IS NOT NULL AND v_status <> 'Active' THEN
		SET p_message = 'Ready';
	ELSEIF v_rental_id IS NULL THEN
		SET p_message = 'Vehicle not found';
	END IF;
END //
DELIMITER ;
CALL sp_get_vehicle_availability('V006', @message);
SELECT @message;

-- c2
DELIMITER //
CREATE PROCEDURE sp_create_rental_transaction (
	IN p_client_id VARCHAR(10), 
    IN p_vehicle_id VARCHAR(10),
	IN p_rental_days INT,
	OUT p_message VARCHAR(100)
)
BEGIN
	DECLARE EXIT handler for sqlexception
    BEGIN
		ROLLBACK;
	END;
    
	START TRANSACTION;
    IF p_rental_days > 0 THEN 
		signal sqlstate '45000'
        set message_text = 'Ngày thuê phải > 0';
	END IF;
END //
DELIMITER ;    