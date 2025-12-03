-- 03_Clinic_Schema_Setup.sql



-- TABLE CREATION


CREATE TABLE clinics (
  cid VARCHAR(50) PRIMARY KEY,
  clinic_name VARCHAR(200),
  city VARCHAR(100),
  state VARCHAR(100),
  country VARCHAR(100)
);

CREATE TABLE customer (
  uid VARCHAR(50) PRIMARY KEY,
  name VARCHAR(200),
  mobile VARCHAR(20)
);

CREATE TABLE clinic_sales (
  oid VARCHAR(50) PRIMARY KEY,
  uid VARCHAR(50),
  cid VARCHAR(50),
  amount DECIMAL(12,2),
  datetime DATETIME,
  sales_channel VARCHAR(50),
  FOREIGN KEY (uid) REFERENCES customer(uid),
  FOREIGN KEY (cid) REFERENCES clinics(cid)
);

CREATE TABLE expenses (
  eid VARCHAR(50) PRIMARY KEY,
  cid VARCHAR(50),
  description VARCHAR(200),
  amount DECIMAL(12,2),
  datetime DATETIME,
  FOREIGN KEY (cid) REFERENCES clinics(cid)
);


-- SAMPLE DATA INSERTS


-- Clinics
INSERT INTO clinics (cid, clinic_name, city, state, country) VALUES
('cnc-0100001', 'XYZ Clinic', 'Bengaluru', 'Karnataka', 'India'),
('cnc-0100002', 'ABC Clinic', 'Hyderabad', 'Telangana', 'India');

-- Customers
INSERT INTO customer (uid, name, mobile) VALUES
('bk-09f3e-95hj', 'Jon Doe', '9712345678'),
('cus-0002', 'Alice', '9812345678');

-- Clinic Sales
INSERT INTO clinic_sales (oid, uid, cid, amount, datetime, sales_channel) VALUES
('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999, '2021-09-23 12:03:22', 'sodat'),
('ord-00100-00101', 'cus-0002', 'cnc-0100002', 15000, '2021-09-10 11:22:10', 'walkin'),
('ord-00100-00102', 'bk-09f3e-95hj', 'cnc-0100001', 10000, '2021-09-25 15:40:55', 'online');

-- Expenses
INSERT INTO expenses (eid, cid, description, amount, datetime) VALUES
('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557, '2021-09-23 07:36:48'),
('exp-0100-00101', 'cnc-0100002', 'maintenance', 1200, '2021-09-11 10:15:00'),
('exp-0100-00102', 'cnc-0100001', 'equipment repair', 800, '2021-09-25 09:45:00');


