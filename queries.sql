
create database users


-- Create Table---

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password TEXT ,
    phone VARCHAR(20) NOT NULL,
    role VARCHAR(20) NOT NULL
        CHECK (role IN ('Admin', 'Customer')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

------Insert data ------
INSERT INTO users (name, email, phone, role) VALUES
('Alice', 'alice@example.com', '1234567890', 'Customer'),
('Bob', 'bob@example.com', '0987654321', 'Admin'),
('Charlie', 'charlie@example.com', '1122334455', 'Customer');

-- Create Table---
CREATE TABLE vehicles (
    vehicle_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(20) NOT NULL
        CHECK (type IN ('car', 'bike', 'truck')),
    model VARCHAR(50) NOT NULL,
    registration_number VARCHAR(50) NOT NULL UNIQUE,
    rental_price DECIMAL(10,2) NOT NULL CHECK (rental_price > 0),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('available', 'rented', 'maintenance'))
);


------Insert data ------
INSERT INTO vehicles 
(name, type, model, registration_number, rental_price, status)
VALUES
('Toyota Corolla', 'car', '2022', 'ABC-123', 50, 'available'),
('Honda Civic', 'car', '2021', 'DEF-456', 60, 'rented'),
('Yamaha R15', 'bike', '2023', 'GHI-789', 30, 'available'),
('Ford F-150', 'truck', '2020', 'JKL-012', 100, 'maintenance');


-- Create Table---
CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
    total_cost DECIMAL(10,2) NOT NULL CHECK (total_cost >= 0),

    CONSTRAINT fk_booking_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_booking_vehicle
        FOREIGN KEY (vehicle_id)
        REFERENCES vehicles(vehicle_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_dates
        CHECK (end_date >= start_date)
);


------Insert data ------
INSERT INTO bookings
( user_id, vehicle_id, start_date, end_date, status, total_cost)
VALUES
( 1, 2, '2023-10-01', '2023-10-05', 'completed', 240),
( 1, 2, '2023-11-01', '2023-11-03', 'completed', 120),
( 3, 2, '2023-12-01', '2023-12-02', 'confirmed', 60),
( 1, 1, '2023-12-10', '2023-12-12', 'pending', 100);



-- Retrieve booking information along with Customer name and Vehicle name.

SELECT
    b.booking_id,
    u.name AS customer_name,
    v.name AS vehicle_name,
    b.start_date,
    b.end_date,
    b.status
FROM bookings b
JOIN users u
    ON b.user_id = u.user_id
JOIN vehicles v
    ON b.vehicle_id = v.vehicle_id
ORDER BY b.booking_id;


--  Find all vehicles that have never been booked.
SELECT
    v.vehicle_id,
    v.name,
    v.type,
    v.model,
    v.registration_number,
    v.rental_price,
    v.status
FROM vehicles v
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.vehicle_id = v.vehicle_id
);


-- Retrieve all available vehicles of a specific type (e.g. cars).
SELECT
    vehicle_id,
    name,
    type,
    model,
    registration_number,
    rental_price,
    status
FROM vehicles
WHERE status = 'available'
  AND type = 'car';


--  Find the total number of bookings for each vehicle and display only those vehicles that have more than 2 bookings.
SELECT
    v.name AS vehicle_name,
    COUNT(b.booking_id) AS total_bookings
FROM bookings b
JOIN vehicles v
    ON b.vehicle_id = v.vehicle_id
GROUP BY v.name
HAVING COUNT(b.booking_id) > 2;
