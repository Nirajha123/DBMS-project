create database DBMSS
Use DBMSS


CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    phone VARCHAR(15),
    address VARCHAR(100)
);

CREATE TABLE Vehicle (
    vehicle_id INT PRIMARY KEY,
    customer_id INT,
    vehicle_number VARCHAR(20),
    vehicle_type VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Service (
    service_id INT PRIMARY KEY,
    service_name VARCHAR(100),
    service_cost DECIMAL(10,2)
);

CREATE TABLE Service_Record (
    record_id INT PRIMARY KEY,
    vehicle_id INT,
    service_id INT,
    service_date DATE,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicle(vehicle_id),
    FOREIGN KEY (service_id) REFERENCES Service(service_id)
);

CREATE TABLE Payment (
    payment_id INT PRIMARY KEY,
    record_id INT UNIQUE,
    amount DECIMAL(10,2),
    payment_status VARCHAR(20),
    FOREIGN KEY (record_id) REFERENCES Service_Record(record_id)
);

INSERT INTO Customer VALUES
(1, 'Amit Sharma', '9800000001', 'Kathmandu'),
(2, 'Sita Rai', '9800000002', 'Pokhara'),
(3, 'Ramesh Thapa', '9800000003', 'Lalitpur'),
(4, 'Nisha Karki', '9800000004', 'Bhaktapur'),
(5, 'Bikash Gurung', '9800000005', 'Chitwan');

INSERT INTO Vehicle VALUES
(101, 1, 'BA-01-1234', 'Car'),
(102, 2, 'GA-02-5678', 'Bike'),
(103, 3, 'LU-03-9876', 'Car'),
(104, 4, 'KO-04-1111', 'Scooter'),
(105, 5, 'NA-05-2222', 'Car');

INSERT INTO Service VALUES
(1, 'Oil Change', 1500.00),
(2, 'Engine Repair', 5000.00),
(3, 'Brake Replacement', 3000.00),
(4, 'General Servicing', 2500.00),
(5, 'Wheel Alignment', 2000.00);

INSERT INTO Service_Record VALUES
(201, 101, 1, '2026-02-01'),
(202, 102, 4, '2026-02-02'),
(203, 103, 2, '2026-02-03'),
(204, 104, 3, '2026-02-05'),
(205, 105, 5, '2026-02-07');

INSERT INTO Payment VALUES
(1, 201, 1500.00, 'Paid'),
(2, 202, 2500.00, 'Paid'),
(3, 203, 5000.00, 'Pending'),
(4, 204, 3000.00, 'Paid'),
(5, 205, 2000.00, 'Paid');

SELECT c.name, v.vehicle_number, v.vehicle_type
FROM Customer c
INNER JOIN Vehicle v
ON c.customer_id = v.customer_id;

SELECT s.service_name
FROM Service s
LEFT JOIN Service_Record sr
ON s.service_id = sr.service_id
WHERE sr.service_id IS NULL;

SELECT vehicle_id, COUNT(record_id) AS total_services
FROM Service_Record
GROUP BY vehicle_id;

SELECT SUM(amount) AS total_revenue
FROM Payment;

SELECT name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Vehicle
    WHERE vehicle_id IN (
        SELECT vehicle_id
        FROM Service_Record
        GROUP BY vehicle_id
        HAVING COUNT(record_id) > 1
    )
);

CREATE VIEW Paid_Services AS
SELECT sr.record_id, c.name, s.service_name, p.amount
FROM Service_Record sr
JOIN Vehicle v ON sr.vehicle_id = v.vehicle_id
JOIN Customer c ON v.customer_id = c.customer_id
JOIN Service s ON sr.service_id = s.service_id
JOIN Payment p ON sr.record_id = p.record_id
WHERE p.payment_status = 'Paid';

SELECT * FROM Paid_Services;

START TRANSACTION;

INSERT INTO Service_Record VALUES (206, 101, 4, '2026-02-10');

INSERT INTO Payment VALUES (6, 206, 2500.00, 'Paid');

COMMIT;