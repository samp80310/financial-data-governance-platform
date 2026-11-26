
-- =====================================================
-- File: 12_run_customer_dq_validation.sql
-- Purpose: Automated Customer Data Quality Validation
-- =====================================================

-- Rule 1: Customer name validation
INSERT INTO master_data.customer_dq_results
(
    customer_id, rule_name, quality_dimension,
    severity, validation_status, issue_description
)
SELECT
    customer_id,
    'CUSTOMER_NAME_REQUIRED',
    'COMPLETENESS',
    'HIGH',
    CASE
        WHEN customer_name IS NULL OR TRIM(customer_name) = ''
        THEN 'FAIL'
        ELSE 'PASS'
    END,
    CASE
        WHEN customer_name IS NULL OR TRIM(customer_name) = ''
        THEN 'Customer name is missing'
        ELSE 'Customer name is valid'
    END
FROM master_data.customer_master;


-- Rule 2: Email validation
INSERT INTO master_data.customer_dq_results
(
    customer_id, rule_name, quality_dimension,
    severity, validation_status, issue_description
)
SELECT
    customer_id,
    'CUSTOMER_EMAIL_VALID',
    'VALIDITY',
    'HIGH',
    CASE
        WHEN email IS NULL OR TRIM(email) = ''
          OR email !~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
        THEN 'FAIL'
        ELSE 'PASS'
    END,
    CASE
        WHEN email IS NULL OR TRIM(email) = ''
        THEN 'Email address is missing'
        WHEN email !~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
        THEN 'Invalid email format'
        ELSE 'Email address is valid'
    END
FROM master_data.customer_master;


-- Rule 3: Phone number validation
INSERT INTO master_data.customer_dq_results
(
    customer_id, rule_name, quality_dimension,
    severity, validation_status, issue_description
)
SELECT
    customer_id,
    'CUSTOMER_PHONE_REQUIRED',
    'COMPLETENESS',
    'MEDIUM',
    CASE
        WHEN phone_number IS NULL OR TRIM(phone_number) = ''
        THEN 'FAIL'
        ELSE 'PASS'
    END,
    CASE
        WHEN phone_number IS NULL OR TRIM(phone_number) = ''
        THEN 'Phone number is missing'
        ELSE 'Phone number is available'
    END
FROM master_data.customer_master;


-- Rule 4: Customer status validation
INSERT INTO master_data.customer_dq_results
(
    customer_id, rule_name, quality_dimension,
    severity, validation_status, issue_description
)
SELECT
    customer_id,
    'CUSTOMER_STATUS_VALID',
    'VALIDITY',
    'HIGH',
    CASE
        WHEN customer_status IS NULL
          OR customer_status NOT IN ('ACTIVE', 'INACTIVE')
        THEN 'FAIL'
        ELSE 'PASS'
    END,
    CASE
        WHEN customer_status IS NULL
          OR customer_status NOT IN ('ACTIVE', 'INACTIVE')
        THEN 'Invalid customer status'
        ELSE 'Customer status is valid'
    END
FROM master_data.customer_master;
