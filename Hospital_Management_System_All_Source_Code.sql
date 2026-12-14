CREATE DATABASE IF NOT EXISTS Hospital_Management;

USE Hospital_Management;

CREATE TABLE Department (
Department_ID INT PRIMARY KEY,
Department_Name VARCHAR(100) NOT NULL UNIQUE,
Location VARCHAR(100),
Contact_Number VARCHAR(20),
Description VARCHAR(500)
);

CREATE TABLE Patient (
Patient_ID INT PRIMARY KEY,
First_Name VARCHAR(60) NOT NULL,
Last_Name VARCHAR(60) NOT NULL,
Date_of_Birth DATE NOT NULL,
Gender VARCHAR(20),
Blood_Group VARCHAR(5),
Phone VARCHAR(20) NOT NULL,
Email VARCHAR(254),
House_No VARCHAR(30),
Street VARCHAR(120),
City VARCHAR(80),
State VARCHAR(80),
Postal_Code VARCHAR(15),
CHECK (Date_of_Birth <= CURRENT_DATE)
);

CREATE TABLE Doctor (
Doctor_ID INT PRIMARY KEY,
Department_ID INT NOT NULL,
Doctor_Name VARCHAR(120) NOT NULL,
Qualification VARCHAR(150),
Specialization VARCHAR(100),
Phone VARCHAR(20),
Email VARCHAR(254),
Experience_Years SMALLINT CHECK (Experience_Years >= 0),
Consultation_Fee DECIMAL(10,2) NOT NULL CHECK (Consultation_Fee >= 0),
FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE Appointment (
Appointment_ID INT PRIMARY KEY,
Patient_ID INT NOT NULL,
Doctor_ID INT NOT NULL,
Appointment_Date DATE NOT NULL,
Appointment_Time TIME NOT NULL,
Appointment_Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
Reason VARCHAR(500),
Booking_Date DATE NOT NULL,
CHECK (Appointment_Status IN ('Scheduled','Completed','Cancelled','No-Show')),
FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Admission (
Admission_ID INT PRIMARY KEY,
Patient_ID INT NOT NULL,
Admission_Date DATE NOT NULL,
Discharge_Date DATE,
Admission_Type VARCHAR(40),
Diagnosis VARCHAR(500),
Admission_Status VARCHAR(20) NOT NULL DEFAULT 'Active',
CHECK (Admission_Status IN ('Active','Discharged','Cancelled')),
CHECK (Discharge_Date IS NULL OR Discharge_Date >= Admission_Date),
CHECK (Admission_Status <> 'Discharged' OR Discharge_Date IS NOT NULL),
FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Room (
Room_ID INT PRIMARY KEY,
Room_Number VARCHAR(20) NOT NULL UNIQUE,
Room_Type VARCHAR(40),
Floor SMALLINT,
Daily_Charge DECIMAL(10,2) NOT NULL CHECK (Daily_Charge >= 0),
Room_Status VARCHAR(20) NOT NULL DEFAULT 'Available',
CHECK (Room_Status IN ('Available','Occupied','Maintenance','Reserved'))
);

CREATE TABLE Room_Allocation (
Allocation_ID INT PRIMARY KEY,
Admission_ID INT NOT NULL,
Room_ID INT NOT NULL,
Allocation_Date DATE NOT NULL,
Release_Date DATE,
CHECK (Release_Date IS NULL OR Release_Date >= Allocation_Date),
FOREIGN KEY (Admission_ID) REFERENCES Admission(Admission_ID),
FOREIGN KEY (Room_ID) REFERENCES Room(Room_ID)
);

CREATE TABLE Prescription (
Prescription_ID INT PRIMARY KEY,
Doctor_ID INT NOT NULL,
Patient_ID INT NOT NULL,
Prescription_Date DATE NOT NULL,
Instructions VARCHAR(1000),
Duration VARCHAR(80),
Diagnosis_Note VARCHAR(500),
FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Medicine (
Medicine_ID INT PRIMARY KEY,
Medicine_Name VARCHAR(150) NOT NULL,
Manufacturer VARCHAR(120),
Medicine_Type VARCHAR(60),
Unit_Price DECIMAL(10,2) NOT NULL CHECK (Unit_Price >= 0),
Stock_Quantity INT NOT NULL CHECK (Stock_Quantity >= 0),
Expiry_Date DATE
);

CREATE TABLE Prescription_Medicine (
Prescription_ID INT NOT NULL,
Medicine_ID INT NOT NULL,
Dosage VARCHAR(100),
Frequency VARCHAR(100),
Duration VARCHAR(80),
Quantity INT NOT NULL CHECK (Quantity > 0),
Instructions VARCHAR(500),
PRIMARY KEY (Prescription_ID, Medicine_ID),
FOREIGN KEY (Prescription_ID) REFERENCES Prescription(Prescription_ID),
FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
);

CREATE TABLE Laboratory_Test (
Test_ID INT PRIMARY KEY,
Test_Name VARCHAR(150) NOT NULL,
Test_Category VARCHAR(100),
Test_Cost DECIMAL(10,2) NOT NULL CHECK (Test_Cost >= 0),
Normal_Range VARCHAR(150),
Test_Description VARCHAR(500)
);

CREATE TABLE Test_Record (
Test_Record_ID INT PRIMARY KEY,
Patient_ID INT NOT NULL,
Test_ID INT NOT NULL,
Test_Date DATE NOT NULL,
Result VARCHAR(1000),
Result_Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
Remarks VARCHAR(500),
CHECK (Result_Status IN ('Pending','Completed','Cancelled')),
FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
FOREIGN KEY (Test_ID) REFERENCES Laboratory_Test(Test_ID)
);

CREATE TABLE Invoice (
Invoice_ID INT PRIMARY KEY,
Patient_ID INT NOT NULL,
Invoice_Date DATE NOT NULL,
Total_Amount DECIMAL(12,2) NOT NULL CHECK (Total_Amount >= 0),
Discount DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (Discount >= 0),
Tax DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (Tax >= 0),
Net_Amount DECIMAL(12,2) NOT NULL CHECK (Net_Amount >= 0),
Invoice_Status VARCHAR(20) NOT NULL DEFAULT 'Unpaid',
CHECK (Invoice_Status IN ('Unpaid','Partially Paid','Paid','Cancelled')),
FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Payment (
Payment_ID INT PRIMARY KEY,
Invoice_ID INT NOT NULL,
Payment_Date DATE NOT NULL,
Amount DECIMAL(12,2) NOT NULL CHECK (Amount >= 0),
Payment_Method VARCHAR(20) NOT NULL,
Transaction_Reference VARCHAR(120),
Payment_Status VARCHAR(30),
CHECK (Payment_Method IN ('Cash','Card','UPI','Bank Transfer')),
FOREIGN KEY (Invoice_ID) REFERENCES Invoice(Invoice_ID)
);

USE Hospital_Management;

INSERT INTO Department VALUES
(10,'Cardiology','Block A','01762-220010','Heart care'),
(20,'Pathology','Block B','01762-220020','Laboratory services');

INSERT INTO Patient VALUES
(101,'Aarav','Sharma','2002-04-12','Male','B+','9876500011','aarav@example.com','12','Model Town','Rajpura','Punjab','140401'),
(102,'Meera','Kaur','1999-09-21','Female','O+','9876500012','meera@example.com','8','Green Avenue','Rajpura','Punjab','140401');

INSERT INTO Doctor VALUES
(201,10,'Dr. Neha Verma','MBBS, MD','Cardiology','9876500101','neha@hospital.com',8,700.00),
(202,20,'Dr. Kabir Singh','MBBS, MD','Pathology','9876500102','kabir@hospital.com',6,500.00);

INSERT INTO Appointment VALUES
(301,101,201,'2026-11-15','10:30:00','Scheduled','Chest discomfort','2026-11-13'),
(302,102,201,'2026-11-16','11:00:00','Scheduled','Routine check-up','2026-11-13');

INSERT INTO Admission VALUES
(401,101,'2026-11-10',NULL,'Emergency','Observation','Active');

INSERT INTO Room VALUES
(501,'A-101','Private',1,2500.00,'Occupied'),
(502,'B-204','General',2,1200.00,'Available');

INSERT INTO Room_Allocation VALUES
(601,401,501,'2026-11-10',NULL);

INSERT INTO Prescription VALUES
(701,201,101,'2026-11-10','Take after meals','5 days','Cardiac observation'),
(702,201,102,'2026-11-13','As directed','3 days','Routine consultation');

INSERT INTO Medicine VALUES
(801,'Aspirin 75 mg','ABC Pharma','Tablet',4.50,500,'2027-12-31'),
(802,'Atorvastatin 10 mg','HealthCare Ltd','Tablet',8.00,300,'2027-10-31');

INSERT INTO Prescription_Medicine VALUES
(701,801,'75 mg','Once daily','5 days',5,'After food'),
(701,802,'10 mg','Once daily','5 days',5,'At night');

INSERT INTO Laboratory_Test VALUES
(901,'Complete Blood Count','Blood',450.00,'Lab reference range','Routine blood profile'),
(902,'Lipid Profile','Blood',800.00,'Lab reference range','Cholesterol assessment');

INSERT INTO Test_Record VALUES
(1001,101,901,'2026-11-10','Within expected limits','Completed','No urgent finding'),
(1002,102,902,'2026-11-13',NULL,'Pending','Report awaited');

INSERT INTO Invoice VALUES
(1101,101,'2026-11-11',5000.00,200.00,240.00,5040.00,'Partially Paid'),
(1102,102,'2026-11-13',1800.00,0.00,90.00,1890.00,'Unpaid');

INSERT INTO Payment VALUES
(1201,1101,'2026-11-11',2500.00,'UPI','TXN-HMS-001','Successful');

SHOW TABLES;

DESCRIBE Patient;

DESCRIBE Prescription_Medicine;

SELECT * FROM Department;

SELECT * FROM Patient;

SELECT * FROM Doctor;

SELECT * FROM Appointment;

SELECT * FROM Admission;

SELECT * FROM Room;

SELECT * FROM Room_Allocation;

SELECT * FROM Prescription;

SELECT * FROM Medicine;

SELECT * FROM Prescription_Medicine;

SELECT * FROM Laboratory_Test;

SELECT * FROM Test_Record;

SELECT * FROM Invoice;

SELECT * FROM Payment;

SELECT a.Appointment_ID,
CONCAT(p.First_Name, ' ', p.Last_Name) AS Patient_Name,
d.Doctor_Name, a.Appointment_Date, a.Appointment_Time,
a.Appointment_Status
FROM Appointment a
JOIN Patient p ON a.Patient_ID = p.Patient_ID
JOIN Doctor d ON a.Doctor_ID = d.Doctor_ID;

SELECT pr.Prescription_ID, p.First_Name, p.Last_Name,
m.Medicine_Name, pm.Dosage, pm.Frequency, pm.Quantity
FROM Prescription pr
JOIN Patient p ON pr.Patient_ID = p.Patient_ID
JOIN Prescription_Medicine pm ON pr.Prescription_ID = pm.Prescription_ID
JOIN Medicine m ON pm.Medicine_ID = m.Medicine_ID;

SELECT ad.Admission_ID, p.First_Name, p.Last_Name,
r.Room_Number, ra.Allocation_Date, ra.Release_Date
FROM Admission ad
JOIN Patient p ON ad.Patient_ID = p.Patient_ID
JOIN Room_Allocation ra ON ad.Admission_ID = ra.Admission_ID
JOIN Room r ON ra.Room_ID = r.Room_ID;

SELECT tr.Test_Record_ID, p.First_Name, p.Last_Name,
lt.Test_Name, tr.Test_Date, tr.Result_Status, tr.Result
FROM Test_Record tr
JOIN Patient p ON tr.Patient_ID = p.Patient_ID
JOIN Laboratory_Test lt ON tr.Test_ID = lt.Test_ID;

SELECT i.Invoice_ID, p.First_Name, p.Last_Name,
i.Net_Amount, pay.Payment_ID, pay.Amount, pay.Payment_Method
FROM Invoice i
JOIN Patient p ON i.Patient_ID = p.Patient_ID
LEFT JOIN Payment pay ON i.Invoice_ID = pay.Invoice_ID;

/*
OPTIONAL NEGATIVE TESTS FROM PHASE 3 — intentionally disabled.
Run each separately only when you want to verify that constraints reject bad data.

-- Duplicate primary key: expected error
INSERT INTO Department (Department_ID, Department_Name)
VALUES (10, 'Duplicate Department');

-- Invalid foreign key: expected error because Patient_ID 9999 does not exist
INSERT INTO Appointment
(Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date,
Appointment_Time, Appointment_Status, Booking_Date)
VALUES (399, 9999, 201, '2026-11-18', '12:00:00',
'Scheduled', '2026-11-13');

-- CHECK violation: expected error because Quantity must be positive
INSERT INTO Prescription_Medicine
(Prescription_ID, Medicine_ID, Quantity)
VALUES (702, 801, 0);
*/


-- ============================================================
-- PHASE 4: STORED-PROGRAM DEFINITIONS
-- ============================================================


-- Stored-program section 1 from Phase 4
USE Hospital_Management;
DELIMITER //
CREATE PROCEDURE sp_process_appointments()
BEGIN
DECLARE v_done INT DEFAULT 0;
DECLARE v_appointment_id INT;
DECLARE v_patient_name VARCHAR(130);
DECLARE v_doctor_name VARCHAR(100);
DECLARE v_date DATE;
DECLARE v_time TIME;
DECLARE appointment_cursor CURSOR FOR
SELECT a.Appointment_ID,
CONCAT(p.First_Name, ' ', p.Last_Name),
d.Doctor_Name,
a.Appointment_Date,
a.Appointment_Time
FROM Appointment a
JOIN Patient p ON p.Patient_ID = a.Patient_ID
JOIN Doctor d ON d.Doctor_ID = a.Doctor_ID
WHERE a.Appointment_Status = 'Scheduled'
ORDER BY a.Appointment_Date, a.Appointment_Time;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
CLOSE appointment_cursor;
RESIGNAL;
END;
OPEN appointment_cursor;
appointment_loop: LOOP
FETCH appointment_cursor
INTO v_appointment_id, v_patient_name, v_doctor_name, v_date, v_time;
IF v_done = 1 THEN
LEAVE appointment_loop;
END IF;
SELECT v_appointment_id AS Appointment_ID,
v_patient_name AS Patient_Name,
v_doctor_name AS Doctor_Name,
v_date AS Appointment_Date,
v_time AS Appointment_Time;
END LOOP;
CLOSE appointment_cursor;
END //
DELIMITER ;


-- Stored-program section 2 from Phase 4
USE Hospital_Management;
DELIMITER //
CREATE PROCEDURE sp_process_invoice_balances()
BEGIN
DECLARE v_done INT DEFAULT 0;
DECLARE v_invoice_id INT;
DECLARE v_net_amount DECIMAL(10,2);
DECLARE v_paid_amount DECIMAL(10,2);
DECLARE v_balance DECIMAL(10,2);
DECLARE invoice_cursor CURSOR FOR
SELECT Invoice_ID, Net_Amount
FROM Invoice
WHERE Invoice_Status <> 'Cancelled'
ORDER BY Invoice_ID;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
CLOSE invoice_cursor;
RESIGNAL;
END;
OPEN invoice_cursor;
invoice_loop: LOOP
FETCH invoice_cursor INTO v_invoice_id, v_net_amount;
IF v_done = 1 THEN
LEAVE invoice_loop;
END IF;
SELECT COALESCE(SUM(Amount), 0.00)
INTO v_paid_amount
FROM Payment
WHERE Invoice_ID = v_invoice_id
AND Payment_Status = 'Successful';
SET v_balance = v_net_amount - v_paid_amount;
SELECT v_invoice_id AS Invoice_ID,
v_net_amount AS Net_Amount,
v_paid_amount AS Successful_Payments,
v_balance AS Remaining_Balance;
END LOOP;
CLOSE invoice_cursor;
END //
DELIMITER ;


-- Stored-program section 3 from Phase 4
USE Hospital_Management;
DELIMITER //
CREATE PROCEDURE sp_record_payment(
IN p_payment_id INT,
IN p_invoice_id INT,
IN p_amount DECIMAL(10,2),
IN p_method VARCHAR(30),
IN p_reference VARCHAR(100),
OUT p_message VARCHAR(200)
)
BEGIN
DECLARE v_net_amount DECIMAL(10,2);
DECLARE v_paid_amount DECIMAL(10,2);
DECLARE v_status VARCHAR(30);
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
SET p_message = 'Payment failed; transaction rolled back.';
RESIGNAL;
END;
START TRANSACTION;
IF p_amount IS NULL OR p_amount <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
END IF;
SELECT Net_Amount, Invoice_Status
INTO v_net_amount, v_status
FROM Invoice
WHERE Invoice_ID = p_invoice_id
FOR UPDATE;
IF v_status = 'Cancelled' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Cannot pay a cancelled invoice';
END IF;
SELECT COALESCE(SUM(Amount), 0.00)
INTO v_paid_amount
FROM Payment
WHERE Invoice_ID = p_invoice_id
AND Payment_Status = 'Successful';
IF p_amount > (v_net_amount - v_paid_amount) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Payment exceeds remaining invoice balance';
END IF;
INSERT INTO Payment
(Payment_ID, Invoice_ID, Payment_Date, Amount,
Payment_Method, Transaction_Reference, Payment_Status)
VALUES
(p_payment_id, p_invoice_id, CURRENT_DATE, p_amount,
p_method, p_reference, 'Successful');
COMMIT;
SET p_message = 'Payment recorded successfully.';
END //
DELIMITER ;


-- Stored-program section 4 from Phase 4
USE Hospital_Management;
DELIMITER //
CREATE PROCEDURE sp_discharge_patient(
IN p_admission_id INT,
OUT p_message VARCHAR(200)
)
BEGIN
DECLARE v_status VARCHAR(30);
DECLARE v_room_id INT;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
SET p_message = 'Discharge failed; transaction rolled back.';
RESIGNAL;
END;
START TRANSACTION;
SELECT Admission_Status
INTO v_status
FROM Admission
WHERE Admission_ID = p_admission_id
FOR UPDATE;
IF v_status <> 'Active' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Only an active admission can be discharged';
END IF;
SELECT Room_ID
INTO v_room_id
FROM Room_Allocation
WHERE Admission_ID = p_admission_id
AND Release_Date IS NULL
LIMIT 1
FOR UPDATE;
UPDATE Admission
SET Discharge_Date = CURRENT_DATE,
Admission_Status = 'Discharged'
WHERE Admission_ID = p_admission_id;
UPDATE Room_Allocation
SET Release_Date = CURRENT_DATE
WHERE Admission_ID = p_admission_id
AND Release_Date IS NULL;
IF v_room_id IS NOT NULL THEN
UPDATE Room
SET Room_Status = 'Available'
WHERE Room_ID = v_room_id;
END IF;
COMMIT;
SET p_message = 'Patient discharged and room released successfully.';
END //
DELIMITER ;


-- Stored-program section 5 from Phase 4
USE Hospital_Management;
DELIMITER //
CREATE FUNCTION fn_patient_age(p_patient_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE v_dob DATE;
DECLARE CONTINUE HANDLER FOR NOT FOUND
SET v_dob = NULL;
SELECT Date_of_Birth
INTO v_dob
FROM Patient
WHERE Patient_ID = p_patient_id;
IF v_dob IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Patient not found or date of birth is missing';
END IF;
IF v_dob > CURRENT_DATE THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Date of birth cannot be in the future';
END IF;
RETURN TIMESTAMPDIFF(YEAR, v_dob, CURRENT_DATE);
END //
DELIMITER ;


-- Stored-program section 6 from Phase 4
USE Hospital_Management;
DELIMITER //
CREATE FUNCTION fn_invoice_balance(p_invoice_id INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE v_net_amount DECIMAL(10,2);
DECLARE v_paid_amount DECIMAL(10,2) DEFAULT 0.00;
DECLARE CONTINUE HANDLER FOR NOT FOUND
SET v_net_amount = NULL;
SELECT Net_Amount
INTO v_net_amount
FROM Invoice
WHERE Invoice_ID = p_invoice_id;
IF v_net_amount IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Invoice not found';
END IF;
SELECT COALESCE(SUM(Amount), 0.00)
INTO v_paid_amount
FROM Payment
WHERE Invoice_ID = p_invoice_id
AND Payment_Status = 'Successful';
RETURN v_net_amount - v_paid_amount;
END //
DELIMITER ;


-- Stored-program section 7 from Phase 4
USE Hospital_Management;
DELIMITER //
CREATE TRIGGER trg_check_room_allocation
BEFORE INSERT ON Room_Allocation
FOR EACH ROW
BEGIN
DECLARE v_count INT DEFAULT 0;
SELECT COUNT(*)
INTO v_count
FROM Room_Allocation
WHERE Room_ID = NEW.Room_ID
AND Release_Date IS NULL;
IF v_count > 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Room already has an active allocation';
END IF;
END //
DELIMITER ;


-- Stored-program section 8 from Phase 4
USE Hospital_Management;
DELIMITER //
CREATE TRIGGER trg_validate_payment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
DECLARE v_net_amount DECIMAL(10,2);
DECLARE v_paid_amount DECIMAL(10,2) DEFAULT 0.00;
IF NEW.Amount IS NULL OR NEW.Amount <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
END IF;
SELECT Net_Amount
INTO v_net_amount
FROM Invoice
WHERE Invoice_ID = NEW.Invoice_ID;
SELECT COALESCE(SUM(Amount), 0.00)
INTO v_paid_amount
FROM Payment
WHERE Invoice_ID = NEW.Invoice_ID
AND Payment_Status = 'Successful';
IF NEW.Payment_Status = 'Successful'
AND NEW.Amount > (v_net_amount - v_paid_amount) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Payment exceeds remaining invoice balance';
END IF;
END //
CREATE TRIGGER trg_update_invoice_status
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
DECLARE v_net_amount DECIMAL(10,2);
DECLARE v_paid_amount DECIMAL(10,2);
IF NEW.Payment_Status = 'Successful' THEN
SELECT Net_Amount
INTO v_net_amount
FROM Invoice
WHERE Invoice_ID = NEW.Invoice_ID;
SELECT COALESCE(SUM(Amount), 0.00)
INTO v_paid_amount
FROM Payment
WHERE Invoice_ID = NEW.Invoice_ID
AND Payment_Status = 'Successful';
UPDATE Invoice
SET Invoice_Status =
CASE
WHEN v_paid_amount >= v_net_amount THEN 'Paid'
WHEN v_paid_amount > 0 THEN 'Partially Paid'
ELSE 'Unpaid'
END
WHERE Invoice_ID = NEW.Invoice_ID;
END IF;
END //
DELIMITER ;


-- ============================================================
-- PHASE 4: EXECUTION AND VERIFICATION
-- ============================================================
USE Hospital_Management;

CALL sp_process_appointments();
CALL sp_process_invoice_balances();

SET @payment_message = '';
CALL sp_record_payment(1202, 1101, 500.00, 'UPI', 'TXN-HMS-002', @payment_message);
SELECT @payment_message AS Result;

SET @discharge_message = '';
CALL sp_discharge_patient(401, @discharge_message);
SELECT @discharge_message AS Result;

SELECT fn_patient_age(101) AS Patient_Age;
SELECT fn_invoice_balance(1101) AS Remaining_Balance;

SHOW PROCEDURE STATUS WHERE Db = 'Hospital_Management';
SHOW FUNCTION STATUS WHERE Db = 'Hospital_Management';
SHOW TRIGGERS FROM Hospital_Management;

SELECT * FROM Appointment;
SELECT * FROM Invoice;
SELECT * FROM Payment;
SELECT * FROM Admission;
SELECT * FROM Room_Allocation;
SELECT * FROM Room;


