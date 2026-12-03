-- MediCare Clinic Database : views_logic.sql  (views, procedure, function, triggers)
USE medicare;

-- ---------- VIEWS ----------
CREATE OR REPLACE VIEW v_appointment_details AS
SELECT a.appointment_id, a.appointment_date, a.appointment_time, a.status,
       CONCAT(p.first_name,' ',p.last_name) AS patient,
       d.full_name AS doctor, s.name AS specialty
FROM appointments a
JOIN patients p    ON p.patient_id = a.patient_id
JOIN doctors d     ON d.doctor_id = a.doctor_id
JOIN specialties s ON s.specialty_id = d.specialty_id;

CREATE OR REPLACE VIEW v_doctor_revenue AS
SELECT d.doctor_id, d.full_name, COUNT(b.bill_id) AS bills, IFNULL(SUM(b.total_amount),0) AS revenue
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
LEFT JOIN bills b        ON b.appointment_id = a.appointment_id
GROUP BY d.doctor_id, d.full_name;

CREATE OR REPLACE VIEW v_low_stock AS
SELECT medicine_id, name, stock_qty FROM medicines WHERE stock_qty < 100;

-- ---------- FUNCTION ----------
DROP FUNCTION IF EXISTS fn_patient_age;
DELIMITER //
CREATE FUNCTION fn_patient_age(p_id INT) RETURNS INT
READS SQL DATA
BEGIN
  DECLARE v_dob DATE;
  SELECT dob INTO v_dob FROM patients WHERE patient_id = p_id;
  RETURN TIMESTAMPDIFF(YEAR, v_dob, CURDATE());
END//
DELIMITER ;

-- ---------- STORED PROCEDURE: generate / refresh a bill ----------
DROP PROCEDURE IF EXISTS sp_generate_bill;
DELIMITER //
CREATE PROCEDURE sp_generate_bill(IN p_appointment_id INT)
BEGIN
  DECLARE v_fee DECIMAL(10,2);
  DECLARE v_meds DECIMAL(10,2);

  SELECT d.consultation_fee INTO v_fee
  FROM appointments a JOIN doctors d ON d.doctor_id = a.doctor_id
  WHERE a.appointment_id = p_appointment_id;

  IF v_fee IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Appointment not found';
  END IF;

  SELECT IFNULL(SUM(pr.quantity * m.unit_price),0) INTO v_meds
  FROM prescriptions pr JOIN medicines m ON m.medicine_id = pr.medicine_id
  WHERE pr.appointment_id = p_appointment_id;

  INSERT INTO bills (appointment_id, consultation_charge, medicine_charge, total_amount, bill_date)
  VALUES (p_appointment_id, v_fee, v_meds, v_fee + v_meds, CURDATE())
  ON DUPLICATE KEY UPDATE consultation_charge = v_fee,
                          medicine_charge = v_meds,
                          total_amount = v_fee + v_meds;
END//
DELIMITER ;

-- ---------- TRIGGERS ----------
-- 1. Block prescriptions when stock is insufficient
DROP TRIGGER IF EXISTS trg_check_stock;
DELIMITER //
CREATE TRIGGER trg_check_stock BEFORE INSERT ON prescriptions
FOR EACH ROW
BEGIN
  DECLARE v_stock INT;
  SELECT stock_qty INTO v_stock FROM medicines WHERE medicine_id = NEW.medicine_id;
  IF v_stock < NEW.quantity THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient medicine stock';
  END IF;
END//
DELIMITER ;

-- 2. Reduce stock after a prescription and write an audit row
DROP TRIGGER IF EXISTS trg_reduce_stock;
DELIMITER //
CREATE TRIGGER trg_reduce_stock AFTER INSERT ON prescriptions
FOR EACH ROW
BEGIN
  UPDATE medicines SET stock_qty = stock_qty - NEW.quantity WHERE medicine_id = NEW.medicine_id;
  INSERT INTO audit_log (table_name, action, details)
  VALUES ('prescriptions','INSERT',
          CONCAT('Appt ',NEW.appointment_id,' medicine ',NEW.medicine_id,' qty ',NEW.quantity));
END//
DELIMITER ;

-- 3. Keep bill total consistent
DROP TRIGGER IF EXISTS trg_bill_total;
DELIMITER //
CREATE TRIGGER trg_bill_total BEFORE INSERT ON bills
FOR EACH ROW
BEGIN
  SET NEW.total_amount = NEW.consultation_charge + NEW.medicine_charge;
END//
DELIMITER ;

-- ---------- DEMO CALLS ----------
SELECT * FROM v_appointment_details;
SELECT * FROM v_doctor_revenue;
SELECT patient_id, first_name, fn_patient_age(patient_id) AS age FROM patients;
CALL sp_generate_bill(9);
SELECT * FROM bills WHERE appointment_id = 9;
