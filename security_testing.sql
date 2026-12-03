-- MediCare Clinic Database : security_testing.sql
USE medicare;

-- ===== SECURITY: role-based users (run as root/admin) =====
CREATE USER IF NOT EXISTS 'reception'@'localhost' IDENTIFIED BY 'Recep#2026';
CREATE USER IF NOT EXISTS 'pharmacist'@'localhost' IDENTIFIED BY 'Pharma#2026';
CREATE USER IF NOT EXISTS 'auditor'@'localhost'    IDENTIFIED BY 'Audit#2026';

GRANT SELECT, INSERT, UPDATE ON medicare.patients     TO 'reception'@'localhost';
GRANT SELECT, INSERT, UPDATE ON medicare.appointments TO 'reception'@'localhost';
GRANT SELECT ON medicare.doctors TO 'reception'@'localhost';
GRANT SELECT, UPDATE ON medicare.medicines TO 'pharmacist'@'localhost';
GRANT SELECT, INSERT ON medicare.prescriptions TO 'pharmacist'@'localhost';
GRANT SELECT ON medicare.v_doctor_revenue TO 'auditor'@'localhost';
GRANT SELECT ON medicare.bills TO 'auditor'@'localhost';
FLUSH PRIVILEGES;
SHOW GRANTS FOR 'reception'@'localhost';

-- ===== TEST 1: trigger blocks over-prescription (expect ERROR 1644) =====
INSERT INTO prescriptions VALUES (10, 6, 999, 'test');

-- ===== TEST 2: valid prescription reduces stock =====
SELECT stock_qty FROM medicines WHERE medicine_id = 1;     -- note value
INSERT INTO prescriptions VALUES (10, 1, 5, '1 tablet daily');
SELECT stock_qty FROM medicines WHERE medicine_id = 1;     -- should be 5 lower
SELECT * FROM audit_log;

-- ===== TEST 3: double-booking rejected (expect ERROR 1062) =====
INSERT INTO appointments (patient_id,doctor_id,appointment_date,appointment_time)
VALUES (5,1,'2026-12-05','10:00');

-- ===== TEST 4: transaction with rollback =====
START TRANSACTION;
  UPDATE bills SET payment_status='Paid', payment_method='Cash' WHERE bill_id = 5;
  SELECT bill_id, payment_status FROM bills WHERE bill_id = 5;   -- Paid (inside txn)
ROLLBACK;
SELECT bill_id, payment_status FROM bills WHERE bill_id = 5;     -- back to Pending

-- ===== TEST 5: foreign key protection (expect ERROR 1451) =====
DELETE FROM doctors WHERE doctor_id = 1;

-- ===== TEST 6: SQL injection note =====
-- Application code must use prepared statements, e.g.
PREPARE stmt FROM 'SELECT * FROM patients WHERE phone = ?';
SET @ph = '9000000001';
EXECUTE stmt USING @ph;
DEALLOCATE PREPARE stmt;

-- ===== BACKUP (run in terminal, not in SQL) =====
-- mysqldump -u root -p medicare > medicare_backup.sql
-- mysql -u root -p -e "CREATE DATABASE medicare_restore"
-- mysql -u root -p medicare_restore < medicare_backup.sql
