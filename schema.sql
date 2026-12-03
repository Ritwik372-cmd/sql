-- MediCare Clinic Database : schema.sql  (MySQL 8.x)
DROP DATABASE IF EXISTS medicare;
CREATE DATABASE medicare CHARACTER SET utf8mb4;
USE medicare;

CREATE TABLE patients (
  patient_id   INT AUTO_INCREMENT PRIMARY KEY,
  first_name   VARCHAR(50)  NOT NULL,
  last_name    VARCHAR(50)  NOT NULL,
  dob          DATE         NOT NULL,
  gender       ENUM('Male','Female','Other') NOT NULL,
  phone        VARCHAR(15)  NOT NULL UNIQUE,
  email        VARCHAR(100) UNIQUE,
  address      VARCHAR(200),
  registered_on DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE specialties (
  specialty_id INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE doctors (
  doctor_id    INT AUTO_INCREMENT PRIMARY KEY,
  full_name    VARCHAR(100) NOT NULL,
  specialty_id INT NOT NULL,
  phone        VARCHAR(15) NOT NULL UNIQUE,
  email        VARCHAR(100) UNIQUE,
  consultation_fee DECIMAL(8,2) NOT NULL CHECK (consultation_fee >= 0),
  CONSTRAINT fk_doc_spec FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id)
);

CREATE TABLE appointments (
  appointment_id   INT AUTO_INCREMENT PRIMARY KEY,
  patient_id       INT NOT NULL,
  doctor_id        INT NOT NULL,
  appointment_date DATE NOT NULL,
  appointment_time TIME NOT NULL,
  status ENUM('Scheduled','Completed','Cancelled','No-Show') NOT NULL DEFAULT 'Scheduled',
  reason           VARCHAR(200),
  CONSTRAINT fk_app_pat FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
  CONSTRAINT fk_app_doc FOREIGN KEY (doctor_id)  REFERENCES doctors(doctor_id),
  -- a doctor cannot be double-booked
  CONSTRAINT uq_doctor_slot UNIQUE (doctor_id, appointment_date, appointment_time)
);

CREATE TABLE medicines (
  medicine_id  INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(100) NOT NULL UNIQUE,
  manufacturer VARCHAR(100),
  unit_price   DECIMAL(8,2) NOT NULL CHECK (unit_price >= 0),
  stock_qty    INT NOT NULL DEFAULT 0 CHECK (stock_qty >= 0)
);

-- Junction table: many medicines per appointment, many appointments per medicine
CREATE TABLE prescriptions (
  appointment_id INT NOT NULL,
  medicine_id    INT NOT NULL,
  quantity       INT NOT NULL CHECK (quantity > 0),
  dosage         VARCHAR(100),
  PRIMARY KEY (appointment_id, medicine_id),
  CONSTRAINT fk_pr_app FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
  CONSTRAINT fk_pr_med FOREIGN KEY (medicine_id)    REFERENCES medicines(medicine_id)
);

CREATE TABLE bills (
  bill_id             INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id      INT NOT NULL UNIQUE,      -- one bill per appointment
  consultation_charge DECIMAL(10,2) NOT NULL,
  medicine_charge     DECIMAL(10,2) NOT NULL DEFAULT 0,
  total_amount        DECIMAL(10,2) NOT NULL,
  payment_status      ENUM('Pending','Paid') NOT NULL DEFAULT 'Pending',
  payment_method      ENUM('Cash','Card','UPI'),
  bill_date           DATE NOT NULL,
  CONSTRAINT fk_bill_app FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

CREATE TABLE audit_log (
  log_id     INT AUTO_INCREMENT PRIMARY KEY,
  table_name VARCHAR(50),
  action     VARCHAR(50),
  details    VARCHAR(255),
  logged_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_app_date ON appointments(appointment_date);
CREATE INDEX idx_app_patient ON appointments(patient_id);
