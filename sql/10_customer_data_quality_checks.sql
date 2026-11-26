
-- =====================================================
-- File: 10_customer_data_quality_checks.sql
-- Project: Financial Data Governance Platform
-- Purpose: Customer Master Data Quality Validation
-- =====================================================

-- 1. Check duplicate email addresses
SELECT
    email,
    COUNT(*) AS duplicate_count
FROM master_data.customer_master
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;


-- 2. Check missing email addresses
SELECT *
FROM master_data.customer_master
WHERE email IS NULL OR TRIM(email) = '';


-- 3. Check invalid email formats
SELECT *
FROM master_data.customer_master
WHERE email IS NOT NULL
AND email !~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$';


-- 4. Check missing customer names
SELECT *
FROM master_data.customer_master
WHERE customer_name IS NULL
OR TRIM(customer_name) = '';


-- 5. Check invalid customer statuses
SELECT *
FROM master_data.customer_master
WHERE customer_status NOT IN ('ACTIVE', 'INACTIVE');


-- 6. Check missing phone numbers
SELECT *
FROM master_data.customer_master
WHERE phone_number IS NULL
OR TRIM(phone_number) = '';
