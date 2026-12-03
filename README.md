# MediCare Clinic – Relational Database Project (MySQL 8)

## 1. Problem note and ER diagram

**Problem.** MediCare is a multi-speciality clinic that stores patient, doctor, appointment, medicine and billing data in separate spreadsheets. The same details (e.g. a patient's phone, a doctor's fee) are typed many times, so values drift and errors appear. This project replaces the spreadsheets with one normalised relational database that removes duplication, enforces rules (no double-booking, no negative stock) and produces basic reports.

**Tables, keys and relationships**

| Table | Primary key | Foreign keys |
|---|---|---|
| patients | patient_id | – |
| specialties | specialty_id | – |
| doctors | doctor_id | specialty_id → specialties |
| appointments | appointment_id | patient_id → patients, doctor_id → doctors |
| medicines | medicine_id | – |
| prescriptions | (appointment_id, medicine_id) | appointment_id → appointments, medicine_id → medicines |
| bills | bill_id | appointment_id → appointments (UNIQUE, 1:1) |
| audit_log | log_id | – |

Relationships: specialty 1—M doctors; patient 1—M appointments; doctor 1—M appointments; appointment M—N medicines (via prescriptions); appointment 1—1 bill.

```mermaid
erDiagram
  SPECIALTIES ||--o{ DOCTORS : has
  PATIENTS ||--o{ APPOINTMENTS : books
  DOCTORS ||--o{ APPOINTMENTS : attends
  APPOINTMENTS ||--o{ PRESCRIPTIONS : includes
  MEDICINES ||--o{ PRESCRIPTIONS : "prescribed in"
  APPOINTMENTS ||--o| BILLS : generates
  PATIENTS { int patient_id PK  string phone UK }
  DOCTORS { int doctor_id PK  int specialty_id FK  decimal consultation_fee }
  APPOINTMENTS { int appointment_id PK  int patient_id FK  int doctor_id FK  date appointment_date  time appointment_time }
  MEDICINES { int medicine_id PK  decimal unit_price  int stock_qty }
  PRESCRIPTIONS { int appointment_id PK,FK  int medicine_id PK,FK  int quantity }
  BILLS { int bill_id PK  int appointment_id FK,UK  decimal total_amount }
```
*Paste the Mermaid code into draw.io (Arrange → Insert → Advanced → Mermaid) or use MySQL Workbench → Database → Reverse Engineer to produce the diagram screenshot.*

## 2. Normalisation (spreadsheet → 3NF)

**Original spreadsheet (UNF)** – one row per visit, with repeating groups:

| Patient | Phone | DoctorName | Specialty | Fee | Date | Medicines | Total |
|---|---|---|---|---|---|---|---|
| Arjun Roy | 9000000001 | Dr. Anita Sen | General Medicine | 500 | 2026-11-02 | Paracetamol x10, Cetirizine x5 | 540 |

Problems: repeated patient/doctor data, several medicines in one cell, total can disagree with items.

**1NF** – atomic values, no repeating groups: split "Medicines" into one row per medicine.
Key: (Appointment, Medicine). Patient and doctor details are still repeated.

**2NF** – remove partial dependencies on part of the composite key:
- Patient, doctor, specialty, fee, date depend only on the appointment → `appointments`.
- Medicine name, price depend only on the medicine → `medicines`.
- Quantity depends on the full key → `prescriptions`.

**3NF** – remove transitive dependencies (non-key → non-key):
- appointment → doctor → specialty, fee: moved into `doctors` and `specialties`.
- appointment → patient → phone, DOB, address: moved into `patients`.
- Bill total derived from fee + medicine charges is stored once in `bills` and kept consistent by trigger `trg_bill_total`.

Result: 8 tables, each fact stored once.

## 3. How to run (order matters)

1. `schema.sql`  – creates database and tables
2. `data.sql`    – inserts sample rows (8 patients, 5 doctors, 12 appointments, 8 medicines, 12 prescriptions, 8 bills)
3. `views_logic.sql` – views, function, procedure, triggers (+ demo calls)
4. `queries.sql` – 9 queries/reports
5. `security_testing.sql` – users/privileges, tests, transaction, backup commands

Screenshots to capture: Workbench schema tree, `SELECT * FROM` each table, result of each query in `queries.sql`, views output, `CALL sp_generate_bill(9)`, trigger error in Test 1, stock before/after in Test 2.

## 4. Query explanations (task 4)

- **Q1** joins four tables to list completed visits with patient, doctor, specialty.
- **Q2** groups bills by doctor to show revenue – useful for management.
- **Q3** lists patients with pending bills so reception can follow up.
- **Q4** ranks medicines by total quantity prescribed.
- **Q5** uses HAVING to find patients seen by more than one doctor.
- **Q6** LEFT JOIN finds patients with no upcoming appointment.
- **Q7–Q9** stock alert, above-average bills (subquery), monthly revenue.

## 5. Views and database logic (task 5)

- Views: `v_appointment_details`, `v_doctor_revenue`, `v_low_stock`.
- Function: `fn_patient_age(id)`.
- Procedure: `sp_generate_bill(appointment_id)` computes consultation + medicine charges and inserts/updates the bill.
- Triggers: `trg_check_stock` (rejects over-prescription), `trg_reduce_stock` (reduces stock + audit log), `trg_bill_total` (keeps total correct).

## 6. Testing, security and report (task 6)

**Test checklist**

| # | Test | Expected | Result |
|---|---|---|---|
| 1 | Prescribe more than stock | Error "Insufficient medicine stock" | ☐ |
| 2 | Valid prescription | Stock reduces, audit row added | ☐ |
| 3 | Double-book a doctor slot | Duplicate key error | ☐ |
| 4 | Transaction + ROLLBACK | Bill status reverts to Pending | ☐ |
| 5 | Delete doctor with appointments | Foreign key error | ☐ |
| 6 | Prepared statement lookup | Returns one patient | ☐ |
| 7 | Login as `reception`, try `SELECT * FROM bills` | Permission denied | ☐ |

**Security measures:** role-based MySQL users with least privilege, constraints (PK/FK/UNIQUE/CHECK), prepared statements against SQL injection, `mysqldump` backup and restore test, audit log table.

**Conclusion:** the database removes duplicate data, prevents invalid entries and gives quick reports. Possible future work: patient medical history table, insurance claims, a web front-end.
