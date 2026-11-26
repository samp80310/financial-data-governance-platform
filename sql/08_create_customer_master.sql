-- =====================================================
-- File: 08_create_customer_master.sql
-- Project: Financial Data Governance Platform
-- Purpose: Create Customer Master Table
-- =====================================================

CREATE SCHEMA IF NOT EXISTS master_data;

CREATE TABLE IF NOT EXISTS master_data.customer_master
(
    customer_id       VARCHAR(50) PRIMARY KEY,
    customer_name     VARCHAR(150) NOT NULL,
    email             VARCHAR(150),
    phone_number      VARCHAR(20),
    date_of_birth     DATE,
    customer_type     VARCHAR(50),
    customer_status   VARCHAR(30) DEFAULT 'ACTIVE',
    country           VARCHAR(100),
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create index for customer email
CREATE INDEX IF NOT EXISTS idx_customer_email
ON master_data.customer_master(email);

-- Create index for customer status
CREATE INDEX IF NOT EXISTS idx_customer_status
ON master_data.customer_master(customer_status);