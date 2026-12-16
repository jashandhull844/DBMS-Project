-- PAWFECT: PET ADOPTION MANAGEMENT SYSTEM
-- Combined MySQL 8.0+ script based on the user's DBMS project Phases 1-4.
-- Run this file ONCE in MySQL Workbench on a fresh schema.
-- It creates: 9 normalized tables, sample data, verification queries,
-- 2 cursor procedures, 2 business procedures, 2 functions and 2 triggers.

CREATE DATABASE IF NOT EXISTS pawfect_adoption_db;
USE pawfect_adoption_db;

-- ================================================================
-- PHASE 1 + PHASE 2 + PHASE 3: RELATIONAL TABLE IMPLEMENTATION
-- ================================================================

CREATE TABLE shelter (
    shelter_id INT AUTO_INCREMENT PRIMARY KEY,
    shelter_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) UNIQUE,
    street VARCHAR(120),
    city VARCHAR(60),
    state VARCHAR(60),
    pin_code VARCHAR(10)
) ENGINE=InnoDB;

CREATE TABLE adopter (
    adopter_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) UNIQUE,
    street VARCHAR(120),
    city VARCHAR(60),
    state VARCHAR(60),
    pin_code VARCHAR(10)
) ENGINE=InnoDB;

CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    staff_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) UNIQUE,
    role VARCHAR(50) NOT NULL,
    shelter_id INT NOT NULL,
    CONSTRAINT fk_staff_shelter FOREIGN KEY (shelter_id)
        REFERENCES shelter(shelter_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pet (
    pet_id INT AUTO_INCREMENT PRIMARY KEY,
    pet_name VARCHAR(80) NOT NULL,
    pet_type VARCHAR(30) NOT NULL,
    breed VARCHAR(60) DEFAULT 'Mixed',
    age DECIMAL(4,1),
    gender ENUM('Male','Female','Unknown') NOT NULL,
    color VARCHAR(40),
    health_status VARCHAR(80) NOT NULL,
    adoption_status ENUM('Available','Pending','Adopted') NOT NULL DEFAULT 'Available',
    date_of_birth DATE,
    shelter_id INT NOT NULL,
    CONSTRAINT chk_pet_age CHECK (age IS NULL OR age >= 0),
    CONSTRAINT fk_pet_shelter FOREIGN KEY (shelter_id)
        REFERENCES shelter(shelter_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE adoption_application (
    application_id INT AUTO_INCREMENT PRIMARY KEY,
    adopter_id INT NOT NULL,
    pet_id INT NOT NULL,
    application_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    application_status ENUM('Pending','Approved','Rejected') NOT NULL DEFAULT 'Pending',
    remarks TEXT,
    CONSTRAINT fk_application_adopter FOREIGN KEY (adopter_id)
        REFERENCES adopter(adopter_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_application_pet FOREIGN KEY (pet_id)
        REFERENCES pet(pet_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE vaccination (
    vaccination_id INT AUTO_INCREMENT PRIMARY KEY,
    pet_id INT NOT NULL,
    vaccine_name VARCHAR(100) NOT NULL,
    vaccination_date DATE NOT NULL,
    next_due_date DATE,
    notes TEXT,
    CONSTRAINT fk_vaccination_pet FOREIGN KEY (pet_id)
        REFERENCES pet(pet_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE medical_record (
    medical_record_id INT AUTO_INCREMENT PRIMARY KEY,
    pet_id INT NOT NULL,
    record_date DATE NOT NULL,
    health_condition VARCHAR(150) NOT NULL,
    treatment_details TEXT,
    vet_name VARCHAR(100),
    CONSTRAINT fk_medical_pet FOREIGN KEY (pet_id)
        REFERENCES pet(pet_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE appointment (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    adopter_id INT NOT NULL,
    pet_id INT NOT NULL,
    staff_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    appointment_status ENUM('Scheduled','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT fk_appointment_adopter FOREIGN KEY (adopter_id) REFERENCES adopter(adopter_id),
    CONSTRAINT fk_appointment_pet FOREIGN KEY (pet_id) REFERENCES pet(pet_id),
    CONSTRAINT fk_appointment_staff FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
) ENGINE=InnoDB;

CREATE TABLE adoption (
    adoption_id INT AUTO_INCREMENT PRIMARY KEY,
    pet_id INT NOT NULL UNIQUE,
    adopter_id INT NOT NULL,
    application_id INT NOT NULL UNIQUE,
    adoption_date DATE NOT NULL,
    adoption_status VARCHAR(30) NOT NULL DEFAULT 'Completed',
    follow_up_date DATE,
    CONSTRAINT fk_adoption_pet FOREIGN KEY (pet_id) REFERENCES pet(pet_id),
    CONSTRAINT fk_adoption_adopter FOREIGN KEY (adopter_id) REFERENCES adopter(adopter_id),
    CONSTRAINT fk_adoption_application FOREIGN KEY (application_id)
        REFERENCES adoption_application(application_id)
) ENGINE=InnoDB;

-- ================================================================
-- PHASE 3: SAMPLE DATA (same sample entities/records as the report)
-- ================================================================

INSERT INTO shelter
(shelter_id, shelter_name, phone, email, street, city, state, pin_code)
VALUES
(1, 'Pawfect Animal Shelter', '9876500100', 'shelter@example.com',
 'Model Town', 'Patiala', 'Punjab', '147001');

INSERT INTO adopter
(adopter_id, first_name, last_name, phone, email, street, city, state, pin_code)
VALUES
(1, 'Aarav', 'Sharma', '9876500101', 'aarav@example.com', 'Sector 10', 'Patiala', 'Punjab', '147001'),
(2, 'Meera', 'Kaur', '9876500102', 'meera@example.com', 'Civil Lines', 'Patiala', 'Punjab', '147001');

INSERT INTO staff
(staff_id, staff_name, phone, email, role, shelter_id)
VALUES
(1, 'Riya Singh', '9876500103', 'riya@example.com', 'Coordinator', 1);

INSERT INTO pet
(pet_id, pet_name, pet_type, breed, age, gender, color, health_status,
 adoption_status, date_of_birth, shelter_id)
VALUES
(1, 'Bruno', 'Dog', 'Indie', 3, 'Male', 'Brown', 'Healthy', 'Available', '2022-03-15', 1),
(2, 'Milo', 'Cat', 'Persian', 2, 'Male', 'White', 'Healthy', 'Pending', '2023-06-01', 1);

INSERT INTO adoption_application
(application_id, adopter_id, pet_id, application_date, application_status, remarks)
VALUES
(1, 1, 1, '2026-01-10', 'Pending', 'First adoption request'),
(2, 2, 2, '2026-01-11', 'Pending', 'Interested in adopting Milo');

INSERT INTO vaccination
(pet_id, vaccine_name, vaccination_date, next_due_date, notes)
VALUES
(1, 'Rabies', '2025-11-01', '2026-11-01', 'Routine vaccination');

INSERT INTO medical_record
(pet_id, record_date, health_condition, treatment_details, vet_name)
VALUES
(1, '2025-10-15', 'Routine check-up', 'General health check', 'Dr. Mehta');

INSERT INTO appointment
(adopter_id, pet_id, staff_id, appointment_date, appointment_time, appointment_status)
VALUES
(1, 1, 1, '2026-01-20', '11:00:00', 'Scheduled');

-- ================================================================
-- PHASE 3: EXAMPLE JOIN / VERIFICATION QUERIES
-- Run these SELECT statements whenever you want to inspect the data.
-- ================================================================

-- Applications with adopter and pet details
SELECT aa.application_id, a.first_name, a.last_name,
       p.pet_name, aa.application_date, aa.application_status
FROM adoption_application AS aa
JOIN adopter AS a ON aa.adopter_id = a.adopter_id
JOIN pet AS p ON aa.pet_id = p.pet_id;

-- Pets with their shelter
SELECT p.pet_id, p.pet_name, s.shelter_name
FROM pet AS p
JOIN shelter AS s ON p.shelter_id = s.shelter_id;

-- Appointments with adopter, pet and staff
SELECT ap.appointment_id, a.first_name, p.pet_name,
       st.staff_name, ap.appointment_date, ap.appointment_time
FROM appointment AS ap
JOIN adopter AS a ON ap.adopter_id = a.adopter_id
JOIN pet AS p ON ap.pet_id = p.pet_id
JOIN staff AS st ON ap.staff_id = st.staff_id;

-- Vaccination records for pets
SELECT p.pet_name, v.vaccine_name, v.vaccination_date, v.next_due_date
FROM vaccination AS v
JOIN pet AS p ON v.pet_id = p.pet_id;

-- ================================================================
-- PHASE 4: TWO CURSOR PROGRAMS (implemented as stored procedures)
-- ================================================================

DELIMITER //

CREATE PROCEDURE cur_available_pets_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_pet_id INT;
    DECLARE v_pet_name VARCHAR(80);
    DECLARE v_pet_type VARCHAR(30);

    DECLARE pet_cursor CURSOR FOR
        SELECT pet_id, pet_name, pet_type
        FROM pet
        WHERE adoption_status = 'Available'
        ORDER BY pet_name;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_available_pets;
    CREATE TEMPORARY TABLE tmp_available_pets (
        pet_id INT,
        pet_name VARCHAR(80),
        pet_type VARCHAR(30)
    );

    OPEN pet_cursor;
    read_loop: LOOP
        FETCH pet_cursor INTO v_pet_id, v_pet_name, v_pet_type;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO tmp_available_pets VALUES (v_pet_id, v_pet_name, v_pet_type);
    END LOOP;
    CLOSE pet_cursor;

    SELECT * FROM tmp_available_pets ORDER BY pet_name;
    DROP TEMPORARY TABLE tmp_available_pets;
END//

CREATE PROCEDURE cur_pending_applications_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_application_id INT;
    DECLARE v_adopter_name VARCHAR(110);
    DECLARE v_pet_name VARCHAR(80);
    DECLARE v_app_date DATE;

    DECLARE app_cursor CURSOR FOR
        SELECT aa.application_id,
               CONCAT(a.first_name, ' ', a.last_name),
               p.pet_name,
               aa.application_date
        FROM adoption_application AS aa
        JOIN adopter AS a ON aa.adopter_id = a.adopter_id
        JOIN pet AS p ON aa.pet_id = p.pet_id
        WHERE aa.application_status = 'Pending'
        ORDER BY aa.application_date;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_pending_apps;
    CREATE TEMPORARY TABLE tmp_pending_apps (
        application_id INT,
        adopter_name VARCHAR(110),
        pet_name VARCHAR(80),
        application_date DATE
    );

    OPEN app_cursor;
    app_loop: LOOP
        FETCH app_cursor INTO v_application_id, v_adopter_name, v_pet_name, v_app_date;
        IF v_done = 1 THEN
            LEAVE app_loop;
        END IF;
        INSERT INTO tmp_pending_apps
        VALUES (v_application_id, v_adopter_name, v_pet_name, v_app_date);
    END LOOP;
    CLOSE app_cursor;

    SELECT * FROM tmp_pending_apps ORDER BY application_date;
    DROP TEMPORARY TABLE tmp_pending_apps;
END//

-- ================================================================
-- PHASE 4: TWO STORED PROCEDURES
-- ================================================================

CREATE PROCEDURE sp_submit_application(
    IN p_adopter_id INT,
    IN p_pet_id INT,
    IN p_remarks TEXT,
    OUT p_application_id INT
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_application_id = NULL;
        RESIGNAL;
    END;

    SET p_application_id = NULL;
    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM adopter
    WHERE adopter_id = p_adopter_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Adopter does not exist';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM pet
    WHERE pet_id = p_pet_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pet does not exist';
    END IF;

    SELECT adoption_status INTO v_status
    FROM pet
    WHERE pet_id = p_pet_id
    FOR UPDATE;

    IF v_status = 'Adopted' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pet has already been adopted';
    END IF;

    INSERT INTO adoption_application
        (adopter_id, pet_id, application_date, application_status, remarks)
    VALUES
        (p_adopter_id, p_pet_id, CURRENT_DATE, 'Pending', p_remarks);

    SET p_application_id = LAST_INSERT_ID();

    UPDATE pet
    SET adoption_status = 'Pending'
    WHERE pet_id = p_pet_id AND adoption_status = 'Available';

    COMMIT;
END//

CREATE PROCEDURE sp_complete_adoption(
    IN p_application_id INT,
    IN p_follow_up_date DATE,
    OUT p_adoption_id INT
)
BEGIN
    DECLARE v_pet_id INT DEFAULT NULL;
    DECLARE v_adopter_id INT DEFAULT NULL;
    DECLARE v_app_status VARCHAR(20);
    DECLARE v_application_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_adoption_id = NULL;
        RESIGNAL;
    END;

    SET p_adoption_id = NULL;
    START TRANSACTION;

    SELECT COUNT(*) INTO v_application_count
    FROM adoption_application
    WHERE application_id = p_application_id;

    IF v_application_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Application does not exist';
    END IF;

    SELECT pet_id, adopter_id, application_status
    INTO v_pet_id, v_adopter_id, v_app_status
    FROM adoption_application
    WHERE application_id = p_application_id
    FOR UPDATE;

    IF v_app_status <> 'Approved' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only approved applications can be completed';
    END IF;

    INSERT INTO adoption
        (pet_id, adopter_id, application_id, adoption_date, adoption_status, follow_up_date)
    VALUES
        (v_pet_id, v_adopter_id, p_application_id, CURRENT_DATE, 'Completed', p_follow_up_date);

    SET p_adoption_id = LAST_INSERT_ID();

    UPDATE pet
    SET adoption_status = 'Adopted'
    WHERE pet_id = v_pet_id;

    COMMIT;
END//

-- ================================================================
-- PHASE 4: TWO USER-DEFINED FUNCTIONS
-- ================================================================

CREATE FUNCTION fn_pet_age_years(p_birth_date DATE)
RETURNS INT
NOT DETERMINISTIC
NO SQL
BEGIN
    IF p_birth_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Birth date cannot be NULL';
    END IF;

    IF p_birth_date > CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Birth date cannot be in the future';
    END IF;

    RETURN TIMESTAMPDIFF(YEAR, p_birth_date, CURRENT_DATE);
END//

CREATE FUNCTION fn_pending_application_count(p_pet_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    IF p_pet_id IS NULL OR p_pet_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A valid pet ID is required';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM adoption_application
    WHERE pet_id = p_pet_id
      AND application_status = 'Pending';

    RETURN v_count;
END//

-- ================================================================
-- PHASE 4: TWO TRIGGERS
-- ================================================================

CREATE TRIGGER trg_validate_application_before_insert
BEFORE INSERT ON adoption_application
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT adoption_status INTO v_status
    FROM pet
    WHERE pet_id = NEW.pet_id;

    IF v_status = 'Adopted' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Applications are not allowed for adopted pets';
    END IF;
END//

CREATE TRIGGER trg_validate_adoption_before_insert
BEFORE INSERT ON adoption
FOR EACH ROW
BEGIN
    DECLARE v_app_status VARCHAR(20);
    DECLARE v_app_pet_id INT;
    DECLARE v_app_adopter_id INT;

    SELECT application_status, pet_id, adopter_id
    INTO v_app_status, v_app_pet_id, v_app_adopter_id
    FROM adoption_application
    WHERE application_id = NEW.application_id;

    IF v_app_status <> 'Approved' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Application must be approved first';
    END IF;

    IF v_app_pet_id <> NEW.pet_id OR v_app_adopter_id <> NEW.adopter_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Adoption details do not match the application';
    END IF;
END//

DELIMITER ;

-- ================================================================
-- PHASE 4: SAFE DEMONSTRATION CALLS / READ-ONLY TESTS
-- The cursor and function calls below do not change the sample records.
-- Run procedure demos separately when you are ready to insert new records.
-- ================================================================

CALL cur_available_pets_report();
CALL cur_pending_applications_report();

SELECT fn_pet_age_years('2022-03-15') AS age_years;
SELECT fn_pending_application_count(1) AS pending_requests;

SELECT pet_id, pet_name,
       fn_pending_application_count(pet_id) AS pending_requests
FROM pet;

-- Other useful verification commands:
SHOW TABLES;
DESCRIBE pet;
SHOW CREATE TABLE adoption;
SELECT * FROM shelter;
SELECT * FROM adopter;
SELECT * FROM staff;
SELECT * FROM pet;
SELECT * FROM adoption_application;
SELECT * FROM vaccination;
SELECT * FROM medical_record;
SELECT * FROM appointment;
SELECT * FROM adoption;

-- Optional procedure demonstrations (execute manually, not automatically):
-- 1) Submit a new application:
-- SET @new_app_id = NULL;
-- CALL sp_submit_application(1, 1, 'Interested in adopting Bruno', @new_app_id);
-- SELECT @new_app_id AS new_application_id;
--
-- 2) Complete an adoption ONLY after its application is approved:
-- UPDATE adoption_application SET application_status = 'Approved' WHERE application_id = 1;
-- SET @new_adoption_id = NULL;
-- CALL sp_complete_adoption(1, '2026-02-20', @new_adoption_id);
-- SELECT @new_adoption_id AS new_adoption_id;
--
-- Negative constraint tests from Phase 3 (run one at a time; errors are expected):
-- INSERT INTO adopter(first_name,last_name,phone,email)
-- VALUES ('Test','User','9000000000','aarav@example.com');
-- INSERT INTO vaccination(pet_id,vaccine_name,vaccination_date)
-- VALUES (999,'Rabies',CURRENT_DATE);
-- UPDATE pet SET age = -2 WHERE pet_id = 1;
