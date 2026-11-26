
-- =====================================================
-- File: 09_insert_customer_master_data.sql
-- Purpose: Insert synthetic customer master records
-- =====================================================

INSERT INTO master_data.customer_master
(
    customer_id,
    customer_name,
    email,
    phone_number,
    date_of_birth,
    customer_type,
    customer_status,
    country
)
VALUES
('CUST001', 'Test Customer 001', 'customer001@example.com', '0000000001', '1990-05-15', 'INDIVIDUAL', 'ACTIVE', 'India'),
('CUST002', 'Test Customer 002', 'customer002@example.com', '0000000002', '1988-08-20', 'INDIVIDUAL', 'ACTIVE', 'India'),
('CUST003', 'Test Customer 003', 'customer003@example.com', '0000000003', '1985-03-10', 'INDIVIDUAL', 'ACTIVE', 'South Africa'),
('CUST004', 'Test Customer 004', 'customer004@example.com', '0000000004', '1992-11-25', 'INDIVIDUAL', 'INACTIVE', 'India'),
('CUST005', 'Test Customer 005', 'customer005@example.com', '0000000005', '1995-01-12', 'INDIVIDUAL', 'ACTIVE', 'South Africa'),
('CUST006', 'Demo Business 006', 'business006@example.com', '0000000006', '2000-01-01', 'BUSINESS', 'ACTIVE', 'South Africa'),
('CUST007', 'Test Customer 007', 'customer007@example.com', '0000000007', '1987-07-18', 'INDIVIDUAL', 'ACTIVE', 'India'),
('CUST008', 'Test Customer 008', 'customer008@example.com', '0000000008', '1993-09-05', 'INDIVIDUAL', 'ACTIVE', 'India');

SELECT COUNT(*) AS total_customers
FROM master_data.customer_master;
