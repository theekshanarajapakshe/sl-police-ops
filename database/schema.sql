-- POLICE OPS DATABASE SCHEMA
-- Compatible with MySQL / MariaDB

CREATE DATABASE IF NOT EXISTS sl_police_ops;
USE sl_police_ops;

-- 1. USERS TABLE
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    police_id VARCHAR(20) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    rank VARCHAR(50),
    station_code VARCHAR(20),
    hashed_password VARCHAR(255) NOT NULL,
    role ENUM('officer', 'admin', 'super_admin') DEFAULT 'officer',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. DRIVERS TABLE
CREATE TABLE IF NOT EXISTS drivers (
    nic VARCHAR(12) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    address TEXT,
    dob DATE,
    blood_group VARCHAR(5),
    contact_number VARCHAR(15),
    license_number VARCHAR(20) UNIQUE NOT NULL,
    license_issued_date DATE,
    license_expiry_date DATE NOT NULL,
    license_classes VARCHAR(50), -- Comma separated e.g. "A,B"
    license_status ENUM('active', 'suspended', 'expired', 'revoked') DEFAULT 'active',
    wanted_status BOOLEAN DEFAULT FALSE,
    photo_url VARCHAR(255)
);

-- 3. VEHICLES TABLE
CREATE TABLE IF NOT EXISTS vehicles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    number_plate VARCHAR(15) UNIQUE NOT NULL,
    chassis_number VARCHAR(50),
    engine_number VARCHAR(50),
    make VARCHAR(50),
    model VARCHAR(50),
    year INT,
    fuel_type VARCHAR(20),
    color VARCHAR(20),
    owner_nic VARCHAR(12),
    registered_date DATE,
    registration_expiry_date DATE,
    insurance_provider VARCHAR(50),
    insurance_expiry_date DATE,
    permit_type ENUM('private', 'commercial', 'three-wheeler') DEFAULT 'private',
    revenue_license_expiry DATE,
    emission_test_expiry DATE,
    stolen_status BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (owner_nic) REFERENCES drivers(nic) ON DELETE SET NULL
);

-- 4. OFFENSES TABLE
CREATE TABLE IF NOT EXISTS offenses (
    offense_code VARCHAR(20) PRIMARY KEY,
    description TEXT NOT NULL,
    legal_reference VARCHAR(100),
    fine_amount DECIMAL(10,2) NOT NULL,
    penalty_points INT DEFAULT 0,
    category ENUM('speeding', 'parking', 'document', 'dangerous', 'dui')
);

-- 5. TICKETS TABLE
CREATE TABLE IF NOT EXISTS tickets (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    offense_code VARCHAR(20),
    vehicle_plate VARCHAR(15),
    officer_id INT, -- Refers to users.id or users.police_id
    nic_of_driver VARCHAR(12),
    ticket_date DATE NOT NULL,
    ticket_time TIME NOT NULL,
    location VARCHAR(100),
    status ENUM('issued', 'paid', 'disputed') DEFAULT 'issued',
    notes TEXT,
    FOREIGN KEY (offense_code) REFERENCES offenses(offense_code),
    FOREIGN KEY (vehicle_plate) REFERENCES vehicles(number_plate),
    FOREIGN KEY (nic_of_driver) REFERENCES drivers(nic)
);

-- 6. BLACKLISTS
CREATE TABLE IF NOT EXISTS vehicle_blacklist (
    id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_plate VARCHAR(15),
    reason VARCHAR(50) DEFAULT 'stolen',
    priority ENUM('high', 'medium'),
    issued_by VARCHAR(20),
    valid_until DATE,
    FOREIGN KEY (vehicle_plate) REFERENCES vehicles(number_plate)
);

-- SAMPLE DATA INSERTS --

INSERT INTO users (police_id, full_name, rank, station_code, hashed_password, role) VALUES 
('COP001', 'Sgt. Kamal Perera', 'Sergeant', 'CMB-01', 'hashed_pass_123', 'officer'),
('ADMIN01', 'DIG Ruwan Silva', 'DIG', 'HQ', 'hashed_pass_admin', 'admin');

INSERT INTO offenses (offense_code, description, fine_amount, category) VALUES
('SPD-01', 'Speeding > 20kmph', 3000.00, 'speeding'),
('DOC-01', 'Expired License', 2500.00, 'document');



INSERT INTO vehicles (number_plate, chassis_number, engine_number, make, model, year, fuel_type, color, owner_nic, registered_date, registration_expiry_date, insurance_provider, insurance_expiry_date, permit_type, revenue_license_expiry, emission_test_expiry, stolen_status) VALUES
-- Private Cars (25 records)
('NP-1234', 'JH4DA9450MS012345', 'F23A12345678', 'Toyota', 'Corolla', 2020, 'Petrol', 'White', '821234567V', '2020-03-15', '2025-03-14', 'Ceylinco Insurance', '2024-03-14', 'private', '2024-03-14', '2024-02-01', FALSE),
('NC-5678', '1HGCM82633A123456', 'K24A98765432', 'Honda', 'Civic', 2021, 'Petrol', 'Black', '831234568V', '2021-06-20', '2026-06-19', 'Sri Lanka Insurance', '2024-06-19', 'private', '2024-06-19', '2024-05-15', FALSE),
('NB-9012', 'KMHCN41C8RU123456', 'G4FC12345678', 'Hyundai', 'Elantra', 2019, 'Petrol', 'Silver', '841234569V', '2019-09-10', '2024-09-09', 'Union Assurance', '2024-09-09', 'private', '2024-09-09', '2024-08-20', FALSE),
('NW-3456', 'MNTAAAD40A0012345', 'K9K87654321', 'Nissan', 'Sunny', 2022, 'Petrol', 'Blue', '851234570V', '2022-01-25', '2027-01-24', 'Co-operative Insurance', '2025-01-24', 'private', '2025-01-24', '2024-12-10', FALSE),
('NC-7890', 'VF1LZ1B0C12345678', 'H5F12345678', 'Renault', 'Kwid', 2021, 'Petrol', 'Red', '861234571V', '2021-11-12', '2026-11-11', 'AIA Insurance', '2024-11-11', 'private', '2024-11-11', '2024-10-05', FALSE),
('NP-2345', 'MBRCM6100J1234567', '4G1512345678', 'Mitsubishi', 'Lancer', 2018, 'Petrol', 'Grey', '871234572V', '2018-04-18', '2024-04-17', 'Ceylinco Insurance', '2024-04-17', 'private', '2024-04-17', '2024-03-25', FALSE),
('NC-6789', 'WBA3A5C50DF123456', 'N20B20123456', 'BMW', '320i', 2022, 'Petrol', 'White', '881234573V', '2022-07-30', '2027-07-29', 'Sri Lanka Insurance', '2025-07-29', 'private', '2025-07-29', '2025-06-15', FALSE),
('NB-0123', 'WDB2030421F123456', 'M27112345678', 'Mercedes', 'C200', 2021, 'Petrol', 'Black', '891234574V', '2021-10-05', '2026-10-04', 'Union Assurance', '2024-10-04', 'private', '2024-10-04', '2024-09-01', FALSE),
('NW-4567', 'YV1MW382482123456', 'B5254T312345', 'Volvo', 'S60', 2020, 'Diesel', 'Silver', '901234575V', '2020-12-22', '2025-12-21', 'Co-operative Insurance', '2024-12-21', 'private', '2024-12-21', '2024-11-10', FALSE),
('NP-8901', 'WAUZZZ8KX9A123456', 'CAEB123456', 'Audi', 'A4', 2019, 'Petrol', 'Blue', '911234576V', '2019-05-14', '2024-05-13', 'AIA Insurance', '2024-05-13', 'private', '2024-05-13', '2024-04-20', FALSE),

-- More Private Cars
('NC-1237', 'SALGA2EF9FA123456', 'TDV6123456', 'Land Rover', 'Evoque', 2023, 'Diesel', 'Green', '921234577V', '2023-02-28', '2028-02-27', 'Ceylinco Insurance', '2025-02-27', 'private', '2025-02-27', '2025-01-15', FALSE),
('NB-5678', 'JTDKB20U383123456', '1NZFE123456', 'Toyota', 'Yaris', 2020, 'Petrol', 'Red', '931234578V', '2020-08-17', '2025-08-16', 'Sri Lanka Insurance', '2024-08-16', 'private', '2024-08-16', '2024-07-10', FALSE),
('NW-9012', 'MR053REH405123456', 'K3VE123456', 'Suzuki', 'Swift', 2021, 'Petrol', 'Yellow', '941234579V', '2021-04-09', '2026-04-08', 'Union Assurance', '2024-04-08', 'private', '2024-04-08', '2024-03-01', FALSE),
('NP-3456', 'MC736CC127G123456', 'RFV1234567', 'Mazda', '3', 2022, 'Petrol', 'Grey', '951234580V', '2022-09-21', '2027-09-20', 'Co-operative Insurance', '2025-09-20', 'private', '2025-09-20', '2025-08-05', FALSE),
('NC-7893', 'KNAFZ417A51234567', 'G4FC123459', 'Kia', 'Cerato', 2020, 'Petrol', 'White', '961234581V', '2020-11-03', '2025-11-02', 'AIA Insurance', '2024-11-02', 'private', '2024-11-02', '2024-10-20', FALSE),

-- Commercial Vehicles - Buses (10 records)
('NW-1122', 'LZYM46C0910123456', 'D4DB1234567', 'Tata', 'Marcopolo', 2019, 'Diesel', 'White', '971234582V', '2019-07-19', '2024-07-18', 'Ceylinco Insurance', '2024-07-18', 'commercial', '2024-07-18', '2024-06-10', FALSE),
('NP-3344', 'ME3S4579KZ1234567', 'OM906LA12345', 'Mercedes', 'O500', 2021, 'Diesel', 'Blue', '981234583V', '2021-12-11', '2026-12-10', 'Sri Lanka Insurance', '2024-12-10', 'commercial', '2024-12-10', '2024-11-05', FALSE),
('NC-5566', 'LZR52C030D1234567', 'ISUZU6HK1', 'Isuzu', 'NKR', 2020, 'Diesel', 'White', '991234584V', '2020-05-26', '2025-05-25', 'Union Assurance', '2024-05-25', 'commercial', '2024-05-25', '2024-04-15', FALSE),
('NB-7788', 'KPA3DCTC8P1234567', 'D4DD123456', 'Tata', 'LPT 709', 2022, 'Diesel', 'Red', '001234585V', '2022-10-08', '2027-10-07', 'Co-operative Insurance', '2025-10-07', 'commercial', '2025-10-07', '2025-09-01', FALSE),

-- Commercial Vehicles - Lorries/Trucks (8 records)
('NW-9911', 'LFW199LJ2M1234567', '4BD1T12345', 'Ashok Leyland', 'Partner', 2020, 'Diesel', 'White', '011234586V', '2020-02-14', '2025-02-13', 'AIA Insurance', '2024-02-13', 'commercial', '2024-02-13', '2024-01-20', FALSE),
('NP-2233', 'MNTBB2B46L1234567', 'ZD30123456', 'Nissan', 'UD', 2021, 'Diesel', 'Blue', '021234587V', '2021-09-29', '2026-09-28', 'Ceylinco Insurance', '2024-09-28', 'commercial', '2024-09-28', '2024-08-15', FALSE),
('NC-4455', 'KMFPAVJ7L1234567', 'D4DB123890', 'Hyundai', 'HD65', 2019, 'Diesel', 'White', '031234588V', '2019-11-16', '2024-11-15', 'Sri Lanka Insurance', '2024-11-15', 'commercial', '2024-11-15', '2024-10-10', FALSE),
('NB-6677', 'LJ11KBAC9M1234567', 'F1C1234567', 'Mahindra', 'Bolero', 2022, 'Diesel', 'Grey', '041234589V', '2022-04-23', '2027-04-22', 'Union Assurance', '2025-04-22', 'commercial', '2025-04-22', '2025-03-15', FALSE),

-- Three-Wheelers (15 records)
('TR-1234', 'MD2A21AZ2J1234567', '1P52FMH1234', 'Bajaj', 'RE', 2021, 'Petrol', 'Yellow', '051234590V', '2021-01-17', '2026-01-16', 'Ceylinco Insurance', '2024-01-16', 'three-wheeler', '2024-01-16', '2023-12-20', FALSE),
('TR-5678', 'L2YTCKPA9K1234567', '1P52FMI5678', 'Piaggio', 'Ape', 2020, 'Petrol', 'Red', '061234591V', '2020-07-08', '2025-07-07', 'Sri Lanka Insurance', '2024-07-07', 'three-wheeler', '2024-07-07', '2024-06-01', FALSE),
('TR-9012', 'ME3JGK09LJ1234567', 'DK32A12345', 'TVS', 'King', 2022, 'Petrol', 'Green', '071234592V', '2022-12-19', '2027-12-18', 'Union Assurance', '2025-12-18', 'three-wheeler', '2025-12-18', '2025-11-10', FALSE),
('TR-3456', 'MD2A21AZ0L1234567', '1P52FMK9012', 'Bajaj', 'RE', 2021, 'Petrol', 'Blue', '081234593V', '2021-03-25', '2026-03-24', 'Co-operative Insurance', '2024-03-24', 'three-wheeler', '2024-03-24', '2024-02-15', FALSE),
('TR-7890', 'L2YTCKPA3M1234567', '1P52FMH3456', 'Piaggio', 'Ape', 2023, 'Petrol', 'Orange', '091234594V', '2023-05-30', '2028-05-29', 'AIA Insurance', '2025-05-29', 'three-wheeler', '2025-05-29', '2025-04-20', FALSE),
('TR-1122', 'ME3JGK09H1234567', 'DK32B78901', 'TVS', 'King', 2020, 'Petrol', 'White', '101234595V', '2020-08-12', '2025-08-11', 'Ceylinco Insurance', '2024-08-11', 'three-wheeler', '2024-08-11', '2024-07-05', FALSE),

-- Motorcycles (15 records)
('NC-1001', 'ME4JC212K1234567', 'GCPSE1234567', 'Honda', 'CBR 150', 2022, 'Petrol', 'Red', '111234596V', '2022-02-09', '2027-02-08', 'Sri Lanka Insurance', '2025-02-08', 'private', '2025-02-08', '2025-01-01', FALSE),
('NP-2002', 'LALPCKC01L1234567', 'FZ161234567', 'Yamaha', 'FZ', 2021, 'Petrol', 'Blue', '121234597V', '2021-06-15', '2026-06-14', 'Union Assurance', '2024-06-14', 'private', '2024-06-14', '2024-05-10', FALSE),
('NW-3003', 'MD2A21AZ6J1234567', 'GCPSE7654321', 'Honda', 'CB Shine', 2020, 'Petrol', 'Black', '131234598V', '2020-09-27', '2025-09-26', 'Co-operative Insurance', '2024-09-26', 'private', '2024-09-26', '2024-08-20', FALSE),
('NB-4004', 'MH1LF8116K1234567', 'FZ16S987654', 'Yamaha', 'Fazer', 2022, 'Petrol', 'Grey', '141234599V', '2022-11-03', '2027-11-02', 'AIA Insurance', '2025-11-02', 'private', '2025-11-02', '2025-10-01', FALSE),
('NC-5005', 'ME4JC212M1234567', 'GCPSE4567890', 'Honda', 'CBR 250', 2021, 'Petrol', 'White', '151234500V', '2021-04-19', '2026-04-18', 'Ceylinco Insurance', '2024-04-18', 'private', '2024-04-18', '2024-03-10', FALSE),

-- Luxury/Imported Vehicles (5 records)
('NP-9999', 'W1K5J5GB8MN123456', 'M2561234567', 'Mercedes', 'E-Class', 2023, 'Petrol', 'Black', '161234501V', '2023-01-15', '2028-01-14', 'Ceylinco Insurance', '2025-01-14', 'private', '2025-01-14', '2024-12-15', FALSE),
('NC-8888', '5YJSA1E29KF123456', 'EVB12345678', 'Tesla', 'Model 3', 2022, 'Electric', 'Red', '171234502V', '2022-07-22', '2027-07-21', 'Sri Lanka Insurance', '2025-07-21', 'private', '2025-07-21', '2025-06-10', TRUE),
('NB-7777', 'WBA7J0101JG123456', 'B58B30M1234', 'BMW', 'M340i', 2021, 'Petrol', 'Blue', '181234503V', '2021-10-11', '2026-10-10', 'Union Assurance', '2024-10-10', 'private', '2024-10-10', '2024-09-05', FALSE),

-- Commercial Vans (10 records)
('NW-1212', 'MNTVCUD40A0012345', 'YD251234567', 'Nissan', 'NV350', 2022, 'Diesel', 'White', '191234504V', '2022-03-28', '2027-03-27', 'Co-operative Insurance', '2025-03-27', 'commercial', '2025-03-27', '2025-02-20', FALSE),
('NP-3434', 'KMFZVB7HPK1234567', 'D4BH1234567', 'Hyundai', 'H350', 2021, 'Diesel', 'Silver', '201234505V', '2021-08-17', '2026-08-16', 'AIA Insurance', '2024-08-16', 'commercial', '2024-08-16', '2024-07-10', FALSE),
('NC-5656', 'LJYDKGAY7K1234567', '4JJ11234567', 'Isuzu', 'N-Series', 2020, 'Diesel', 'Blue', '211234506V', '2020-12-09', '2025-12-08', 'Ceylinco Insurance', '2024-12-08', 'commercial', '2024-12-08', '2024-11-01', FALSE),

-- Vehicles with Expired Documents (7 records)
('NP-1357', 'JH4DA9450MS987654', 'F23A87654321', 'Toyota', 'Corolla', 2015, 'Petrol', 'Silver', '221234507V', '2015-05-20', '2023-05-19', 'Ceylinco Insurance', '2023-05-19', 'private', '2023-05-19', '2023-04-10', FALSE),
('NC-2468', '1HGCM82633A987654', 'K24A12345987', 'Honda', 'Civic', 2016, 'Petrol', 'Grey', '231234508V', '2016-09-14', '2023-09-13', 'Sri Lanka Insurance', '2023-09-13', 'private', '2023-09-13', '2023-08-05', FALSE),
('TR-9876', 'MD2A21AZ2H1234567', '1P52FMH9012', 'Bajaj', 'RE', 2017, 'Petrol', 'Yellow', '241234509V', '2017-11-28', '2023-11-27', 'Union Assurance', '2023-11-27', 'three-wheeler', '2023-11-27', '2023-10-20', FALSE),

-- Stolen Vehicles (3 records)
('NP-1123', 'WBA3A5C50DF987654', 'N20B20987654', 'BMW', '320i', 2022, 'Petrol', 'White', '251234510V', '2022-02-10', '2027-02-09', 'Ceylinco Insurance', '2025-02-09', 'private', '2025-02-09', '2025-01-05', TRUE),
('NC-4456', 'WAUZZZ8KX9A987654', 'CAEB987654', 'Audi', 'A4', 2021, 'Petrol', 'Black', '261234511V', '2021-07-19', '2026-07-18', 'Sri Lanka Insurance', '2024-07-18', 'private', '2024-07-18', '2024-06-10', TRUE),
('TR-3344', 'L2YTCKPA9K9876543', '1P52FMI9012', 'Piaggio', 'Ape', 2022, 'Petrol', 'Red', '271234512V', '2022-12-05', '2027-12-04', 'Union Assurance', '2025-12-04', 'three-wheeler', '2025-12-04', '2025-11-01', TRUE),

-- Vintage/Classic Vehicles (2 records)
('NC-0001', 'MOR462123456789', 'A125E123456', 'Morris', 'Minor', 1965, 'Petrol', 'Green', '281234513V', '2010-03-20', '2025-03-19', 'Co-operative Insurance', '2024-03-19', 'private', '2024-03-19', '2024-02-10', FALSE),
('NP-0002', 'FAL1234567890', 'KTP1234567', 'Ford', 'Anglia', 1962, 'Petrol', 'Blue', '291234514V', '2015-08-12', '2025-08-11', 'AIA Insurance', '2024-08-11', 'private', '2024-08-11', '2024-07-05', FALSE);
-- (Add more inserts as per requirement)
