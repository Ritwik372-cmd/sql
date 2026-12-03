-- MediCare Clinic Database : data.sql
USE medicare;

INSERT INTO specialties (name) VALUES
('General Medicine'),('Cardiology'),('Pediatrics'),('Dermatology'),('Orthopedics');

INSERT INTO doctors (full_name, specialty_id, phone, email, consultation_fee) VALUES
('Dr. Anita Sen',     1,'9830000001','anita.sen@medicare.test',500),
('Dr. Rahul Mehta',   2,'9830000002','rahul.mehta@medicare.test',900),
('Dr. Priya Das',     3,'9830000003','priya.das@medicare.test',600),
('Dr. Sourav Ghosh',  4,'9830000004','sourav.ghosh@medicare.test',700),
('Dr. Imran Khan',    5,'9830000005','imran.khan@medicare.test',800);

INSERT INTO patients (first_name,last_name,dob,gender,phone,email,address,registered_on) VALUES
('Arjun','Roy','1985-03-14','Male','9000000001','arjun.roy@mail.test','Salt Lake, Kolkata','2026-01-10'),
('Meera','Nair','1972-07-22','Female','9000000002','meera.nair@mail.test','Park Street, Kolkata','2026-02-05'),
('Rohan','Bose','2018-11-02','Male','9000000003',NULL,'Behala, Kolkata','2026-03-18'),
('Sana','Ahmed','1995-05-30','Female','9000000004','sana.ahmed@mail.test','New Town, Kolkata','2026-04-01'),
('Vikram','Singh','1968-01-09','Male','9000000005','vikram.singh@mail.test','Howrah','2026-04-20'),
('Ishita','Paul','2001-09-17','Female','9000000006','ishita.paul@mail.test','Dum Dum, Kolkata','2026-06-12'),
('Karan','Malhotra','1990-12-25','Male','9000000007','karan.m@mail.test','Garia, Kolkata','2026-07-08'),
('Lata','Mishra','1958-04-04','Female','9000000008',NULL,'Jadavpur, Kolkata','2026-09-15');

INSERT INTO medicines (name, manufacturer, unit_price, stock_qty) VALUES
('Paracetamol 500mg','Sun Pharma',2.50,500),
('Amoxicillin 250mg','Cipla',8.00,200),
('Atorvastatin 10mg','Lupin',12.00,150),
('Cetirizine 10mg','Dr. Reddys',3.00,300),
('Ibuprofen 400mg','Abbott',4.50,250),
('Clobetasol Cream','GSK',85.00,40),
('Metformin 500mg','USV',3.50,400),
('ORS Sachet','FDC',15.00,100);

INSERT INTO appointments (patient_id,doctor_id,appointment_date,appointment_time,status,reason) VALUES
(1,1,'2026-11-02','10:00','Completed','Fever and cold'),
(2,2,'2026-11-02','11:00','Completed','High cholesterol check'),
(3,3,'2026-11-03','09:30','Completed','Child fever'),
(4,4,'2026-11-05','14:00','Completed','Skin rash'),
(5,5,'2026-11-06','16:00','Completed','Knee pain'),
(1,2,'2026-11-10','10:30','Completed','Chest discomfort follow-up'),
(6,1,'2026-11-12','12:00','Completed','Throat infection'),
(7,3,'2026-11-15','09:00','Cancelled','Vaccination query'),
(8,1,'2026-11-20','10:00','Completed','Diabetes review'),
(2,1,'2026-12-05','10:00','Scheduled','General check-up'),
(3,3,'2026-12-06','11:00','Scheduled','Follow-up'),
(4,4,'2026-11-25','15:00','No-Show','Skin follow-up');

INSERT INTO prescriptions (appointment_id,medicine_id,quantity,dosage) VALUES
(1,1,10,'1 tablet twice daily'),
(1,4,5,'1 tablet at night'),
(2,3,30,'1 tablet daily'),
(3,1,6,'Half tablet thrice daily'),
(3,8,3,'1 sachet after each loose stool'),
(4,6,1,'Apply twice daily'),
(4,4,10,'1 tablet daily'),
(5,5,15,'1 tablet after meals'),
(6,3,30,'1 tablet daily'),
(7,2,15,'1 capsule thrice daily'),
(7,1,10,'1 tablet when fever'),
(9,7,60,'1 tablet twice daily');

INSERT INTO bills (appointment_id,consultation_charge,medicine_charge,total_amount,payment_status,payment_method,bill_date) VALUES
(1,500,40.00,540.00,'Paid','Cash','2026-11-02'),
(2,900,360.00,1260.00,'Paid','Card','2026-11-02'),
(3,600,60.00,660.00,'Paid','UPI','2026-11-03'),
(4,700,115.00,815.00,'Paid','Cash','2026-11-05'),
(5,800,67.50,867.50,'Pending',NULL,'2026-11-06'),
(6,900,360.00,1260.00,'Paid','Card','2026-11-10'),
(7,500,145.00,645.00,'Pending',NULL,'2026-11-12'),
(9,500,210.00,710.00,'Paid','UPI','2026-11-20');
