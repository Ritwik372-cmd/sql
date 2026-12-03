-- MediCare Clinic Database : queries.sql
USE medicare;

-- Q1. All completed appointments with patient, doctor and specialty (multi-table JOIN)
SELECT a.appointment_id, CONCAT(p.first_name,' ',p.last_name) AS patient,
       d.full_name AS doctor, s.name AS specialty, a.appointment_date
FROM appointments a
JOIN patients p    ON p.patient_id = a.patient_id
JOIN doctors d     ON d.doctor_id = a.doctor_id
JOIN specialties s ON s.specialty_id = d.specialty_id
WHERE a.status = 'Completed'
ORDER BY a.appointment_date;

-- Q2. Revenue per doctor (GROUP BY + SUM)
SELECT d.full_name, COUNT(b.bill_id) AS bills, SUM(b.total_amount) AS revenue
FROM bills b
JOIN appointments a ON a.appointment_id = b.appointment_id
JOIN doctors d      ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.full_name
ORDER BY revenue DESC;

-- Q3. Patients with unpaid (pending) bills
SELECT CONCAT(p.first_name,' ',p.last_name) AS patient, p.phone, b.total_amount
FROM bills b
JOIN appointments a ON a.appointment_id = b.appointment_id
JOIN patients p     ON p.patient_id = a.patient_id
WHERE b.payment_status = 'Pending';

-- Q4. Most prescribed medicines (aggregate + ORDER BY + LIMIT)
SELECT m.name, SUM(pr.quantity) AS total_qty_prescribed
FROM prescriptions pr JOIN medicines m ON m.medicine_id = pr.medicine_id
GROUP BY m.medicine_id, m.name
ORDER BY total_qty_prescribed DESC
LIMIT 3;

-- Q5. Patients who visited more than one doctor (HAVING)
SELECT p.patient_id, CONCAT(p.first_name,' ',p.last_name) AS patient,
       COUNT(DISTINCT a.doctor_id) AS doctors_seen
FROM patients p JOIN appointments a ON a.patient_id = p.patient_id
GROUP BY p.patient_id, patient
HAVING doctors_seen > 1;

-- Q6. Patients with no appointment yet scheduled (LEFT JOIN / NULL check)
SELECT p.patient_id, p.first_name, p.last_name
FROM patients p
LEFT JOIN appointments a ON a.patient_id = p.patient_id AND a.status = 'Scheduled'
WHERE a.appointment_id IS NULL;

-- Q7. Medicines below stock threshold (simple filter)
SELECT name, stock_qty FROM medicines WHERE stock_qty < 100 ORDER BY stock_qty;

-- Q8. Bills above the average bill amount (subquery)
SELECT bill_id, appointment_id, total_amount
FROM bills
WHERE total_amount > (SELECT AVG(total_amount) FROM bills);

-- Q9. Monthly revenue report
SELECT DATE_FORMAT(bill_date,'%Y-%m') AS month, SUM(total_amount) AS revenue
FROM bills GROUP BY month ORDER BY month;
