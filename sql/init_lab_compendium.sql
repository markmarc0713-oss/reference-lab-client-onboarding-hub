CREATE DATABASE IF NOT EXISTS reference_lab_hub;
USE reference_lab_hub;

-- 1. Clinic Onboarding Configuration Table
CREATE TABLE clinic_onboarding_config (
    clinic_id VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(100) NOT NULL,
    mllp_port INT NOT NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    onboarded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO clinic_onboarding_config (clinic_id, clinic_name, mllp_port, status) VALUES
('SUNRISE_CLINIC_NY', 'Sunrise Primary Care Clinic - NY', 6681, 'ACTIVE'),
('HUDSON_FAMILY_MED', 'Hudson Valley Family Medicine', 6682, 'ACTIVE');

-- 2. Lab Test Compendium Mapping Table (Client Local Codes -> Standard CPT & LOINC)
CREATE TABLE lab_compendium_mapping (
    mapping_id INT AUTO_INCREMENT PRIMARY KEY,
    clinic_id VARCHAR(50) NOT NULL,
    local_code VARCHAR(50) NOT NULL,
    local_desc VARCHAR(100),
    standard_cpt VARCHAR(20) NOT NULL,
    standard_loinc VARCHAR(20) NOT NULL,
    standard_name VARCHAR(100) NOT NULL,
    active_flag TINYINT(1) DEFAULT 1,
    UNIQUE KEY uq_clinic_local_code (clinic_id, local_code)
);

INSERT INTO lab_compendium_mapping (clinic_id, local_code, local_desc, standard_cpt, standard_loinc, standard_name) VALUES
('SUNRISE_CLINIC_NY', 'CBC_01', 'Complete Blood Count', '85025', '58410-2', 'CBC with Differential'),
('SUNRISE_CLINIC_NY', 'BMP_01', 'Basic Metabolic Panel', '80048', '24321-2', 'Basic Metabolic Panel'),
('SUNRISE_CLINIC_NY', 'A1C_01', 'Hemoglobin A1c', '83036', '4548-4', 'Hemoglobin A1c'),
('HUDSON_FAMILY_MED', '10023', 'Routine CBC', '85025', '58410-2', 'CBC with Differential'),
('HUDSON_FAMILY_MED', '20045', 'Lipid Panel', '80061', '24331-1', 'Lipid Panel');

-- 3. Normalized Lab Orders & Billing Table (FT1-2 Idempotency Constraint)
CREATE TABLE translated_lab_orders (
    order_pk INT AUTO_INCREMENT PRIMARY KEY,
    clinic_id VARCHAR(50) NOT NULL,
    transaction_id VARCHAR(64) NOT NULL,
    patient_mrn_hash VARCHAR(64) NOT NULL,
    callback_phone VARCHAR(30),
    local_test_code VARCHAR(50) NOT NULL,
    standard_cpt VARCHAR(20) NOT NULL,
    standard_loinc VARCHAR(20) NOT NULL,
    standard_test_name VARCHAR(100) NOT NULL,
    icd10_code VARCHAR(20) NOT NULL,
    order_status VARCHAR(30) DEFAULT 'ACCEPTED',
    received_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_clinic_tx (clinic_id, transaction_id)
);

-- 4. Rejected Order Exceptions Log (For Daily Reconciliation Triage)
CREATE TABLE rejected_order_exceptions (
    exception_id INT AUTO_INCREMENT PRIMARY KEY,
    clinic_id VARCHAR(50) NOT NULL,
    transaction_id VARCHAR(64),
    local_test_code VARCHAR(50),
    icd10_code VARCHAR(20),
    reject_reason VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Daily Order Funnel Reconciliation View
CREATE OR REPLACE VIEW vw_daily_order_reconciliation AS
SELECT 
    c.clinic_id,
    c.clinic_name,
    COUNT(DISTINCT t.order_pk) AS accepted_orders,
    COUNT(DISTINCT r.exception_id) AS rejected_orders,
    (COUNT(DISTINCT t.order_pk) + COUNT(DISTINCT r.exception_id)) AS total_inbound_orders
FROM clinic_onboarding_config c
LEFT JOIN translated_lab_orders t ON c.clinic_id = t.clinic_id AND DATE(t.received_at) = CURDATE()
LEFT JOIN rejected_order_exceptions r ON c.clinic_id = r.clinic_id AND DATE(r.created_at) = CURDATE()
GROUP BY c.clinic_id, c.clinic_name;
