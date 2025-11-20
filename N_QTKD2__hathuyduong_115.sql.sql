-- File: HN_QTKD2__hathuyduong_115.sql
-- Charset/Collation để hỗ trợ tiếng Việt
CREATE DATABASE IF NOT EXISTS flight_booking
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

-- Sử dụng cơ sở dữ liệu vừa tạo
USE flight_booking;
-- Table: Passenger
DROP TABLE IF EXISTS Passenger;
CREATE TABLE Passenger (
  passenger_id VARCHAR(10) NOT NULL,
  passenger_full_name VARCHAR(150) NOT NULL,
  passenger_email VARCHAR(255) NOT NULL,
  passenger_phone VARCHAR(15) NOT NULL,
  passenger_bod DATE,
  passenger_gender ENUM('Nam','Nữ','Khác') DEFAULT 'Khác',
  PRIMARY KEY (passenger_id),
  UNIQUE KEY uq_passenger_email (passenger_email),
  UNIQUE KEY uq_passenger_phone (passenger_phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
-- Table: Flight
DROP TABLE IF EXISTS Flight;
CREATE TABLE Flight (
  flight_id VARCHAR(10) NOT NULL,
  airline_name VARCHAR(100),
  departure_airport VARCHAR(100),
  arrival_airport VARCHAR(100),
  departure_time DATETIME,
  arrival_time DATETIME,
  ticket_price DECIMAL(10,2),
  PRIMARY KEY (flight_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------
-- Table: Booking
-- --------------------------------------------------
DROP TABLE IF EXISTS Booking;
CREATE TABLE Booking (
  booking_id INT NOT NULL AUTO_INCREMENT,
  passenger_id VARCHAR(10) NOT NULL,
  flight_id VARCHAR(10) NOT NULL,
  booking_date DATE,
  booking_status ENUM('Confirmed','Cancelled','Pending') DEFAULT 'Pending',
  ticket_quantity INT NOT NULL DEFAULT 1,
  PRIMARY KEY (booking_id),
  INDEX idx_booking_passenger (passenger_id),
  INDEX idx_booking_flight (flight_id),
  CONSTRAINT fk_booking_passenger
    FOREIGN KEY (passenger_id) REFERENCES Passenger(passenger_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_booking_flight
    FOREIGN KEY (flight_id) REFERENCES Flight(flight_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: Payment
DROP TABLE IF EXISTS Payment;
CREATE TABLE Payment (
  payment_id INT NOT NULL AUTO_INCREMENT,
  booking_id INT NOT NULL,
  payment_method ENUM('Credit Card','Bank Transfer','Cash') NOT NULL,
  payment_amount DECIMAL(10,2) NOT NULL,
  payment_date DATE,
  payment_status ENUM('Success','Failed','Pending') DEFAULT 'Pending',
  PRIMARY KEY (payment_id),
  UNIQUE KEY uq_payment_booking (booking_id), -- giả định 1 booking 1 payment
  INDEX idx_payment_booking (booking_id),
  CONSTRAINT chk_payment_amount_positive CHECK (payment_amount > 0),
  CONSTRAINT fk_payment_booking
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dữ liệu mẫu cho Passenger
INSERT INTO Passenger (passenger_id, passenger_full_name, passenger_email, passenger_phone, passenger_bod, passenger_gender) VALUES
('P0001', 'Nguyen Anh Tuan', 'tuan.nguyen@example.com', '0901234567', '1995-05-15', 'Nam'),
('P0002', 'Tran Thi Mai', 'mai.tran@example.com', '0912345678', '1996-06-16', 'Nữ'),
('P0003', 'Le Minh Tuan', 'tuan.le@example.com', '0923456789', '1997-07-17', 'Nam'),
('P0004', 'Pham Hong Son', 'son.pham@example.com', '0934567890', '1998-08-18', 'Nam'),
('P0005', 'Nguyen Thi Lan', 'lan.nguyen@example.com', '0945678901', '1999-09-19', 'Nữ'),
('P0006', 'Vu Thi Bao', 'bao.vu@example.com', '0956789012', '2000-10-20', 'Nữ'),
('P0007', 'Doan Minh Hoang', 'hoang.doan@example.com', '0967890123', '2001-11-21', 'Nam'),
('P0008', 'Nguyen Thi Thanh', 'thanh.nguyen@example.com', '0978901234', '2002-12-22', 'Nữ'),
('P0009', 'Trinh Bao Vy', 'vy.trinh@example.com', '0989012345', '2003-01-23', 'Nữ'),
('P0010', 'Bui Hoang Nam', 'nam.bui@example.com', '0990123456', '2004-02-24', 'Nam');
-- Dữ liệu mẫu cho Flight
INSERT INTO Flight (flight_id, airline_name, departure_airport, arrival_airport, departure_time, arrival_time, ticket_price) VALUES
('F001', 'VietJet', 'Tan Son Nhat', 'Nha Trang', '2025-03-01 08:00:00', '2025-03-01 10:00:00', 150.50),
('F002', 'Air Vietnam Airlines', 'Noi Bai', 'Hanoi', '2025-03-01 09:00:00', '2025-03-01 11:30:00', 200.00),
('F003', 'Bamboo Airways', 'Da Nang', 'Phu Quoc', '2025-03-01 10:00:00', '2025-03-01 12:00:00', 120.80),
('F004', 'Vietravel Airlines', 'Can Tho', 'Ho Chi Minh', '2025-03-01 11:00:00', '2025-03-01 12:30:00', 180.00);
-- Dữ liệu mẫu cho Booking (20 bản ghi)
-- Các booking_id được gán tự động để thuận tiện cho Payment tham chiếu
INSERT INTO Booking (passenger_id, flight_id, booking_date, booking_status, ticket_quantity) VALUES
('P0001','F001','2025-02-20','Confirmed',1),  -- booking_id = 1
('P0002','F002','2025-02-21','Cancelled',2),  -- 2
('P0003','F003','2025-02-22','Pending',1),    -- 3
('P0004','F004','2025-02-23','Confirmed',3),  -- 4
('P0005','F001','2025-02-24','Pending',1),    -- 5
('P0006','F002','2025-02-25','Confirmed',2),  -- 6
('P0007','F003','2025-02-26','Cancelled',1),  -- 7
('P0008','F004','2025-02-27','Pending',4),    -- 8
('P0009','F001','2025-02-28','Confirmed',1),  -- 9
('P0010','F002','2025-02-28','Pending',1),    -- 10
('P0001','F003','2025-03-01','Confirmed',3),  -- 11
('P0002','F004','2025-03-02','Cancelled',1),  -- 12
('P0003','F001','2025-03-03','Pending',2),  -- 13
('P0004','F002','2025-03-04','Confirmed',1),  -- 14
('P0005','F003','2025-03-05','Cancelled',2),  -- 15
('P0006','F004','2025-03-06','Pending',1),  -- 16
('P0007','F001','2025-03-07','Confirmed',3),  -- 17
('P0008','F002','2025-03-08','Cancelled',2),  -- 18
('P0009','F003','2025-03-09','Pending',1),  -- 19
('P0010','F004','2025-03-10','Confirmed',1);  -- 20
-- Dữ liệu mẫu cho Payment (10 bản ghi tham chiếu booking 1..10)
INSERT INTO Payment (booking_id, payment_method, payment_amount, payment_date, payment_status) VALUES
(1, 'Credit Card', 150.50, '2025-02-20', 'Success'),      -- payment_id = 1
(2, 'Bank Transfer', 200.00, '2025-02-21', 'Failed'),     -- 2
(3, 'Cash', 120.80, '2025-02-22', 'Pending'),             -- 3
(4, 'Credit Card', 180.00, '2025-02-23', 'Success'),      -- 4
(5, 'Bank Transfer', 150.50, '2025-02-24', 'Pending'),    -- 5
(6, 'Cash', 200.00, '2025-02-25', 'Success'),             -- 6
(7, 'Credit Card', 120.80, '2025-02-26', 'Failed'),       -- 7
(8, 'Bank Transfer', 180.00, '2025-02-27', 'Pending'),    -- 8
(9, 'Cash', 150.50, '2025-02-28', 'Success'),             -- 9
(10,'Credit Card',200.00, '2025-03-01', 'Pending');       -- 10

-- PHẦN 3.2: UPDATE trạng thái thanh toán theo yêu cầu
-- - Cập nhật trạng thái thành "Success" nếu payment_amount > 0 AND payment_method = 'Credit Card'
-- - Cập nhật trạng thái thành "Pending" nếu payment_method = 'Bank Transfer' AND payment_amount < 100
-- - Chỉ cập nhật những payment có payment_date < CURRENT_DATE

-- Update 1: credit card và amount > 0 -> Success (và payment_date trước hiện tại)
UPDATE Payment
SET payment_status = 'Success'
WHERE payment_method = 'Credit Card'
  AND payment_amount > 0
  AND payment_date < CURRENT_DATE();

-- Update 2: bank transfer và amount < 100 -> Pending (và payment_date trước hiện tại)
UPDATE Payment
SET payment_status = 'Pending'
WHERE payment_method = 'Bank Transfer'
  AND payment_amount < 100
  AND payment_date < CURRENT_DATE();
