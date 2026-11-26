
-- =====================================================
-- File: 11_create_customer_dq_results.sql
-- Purpose: Store Customer Data Quality Results
-- =====================================================

CREATE TABLE IF NOT EXISTS master_data.customer_dq_results
(
    result_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id VARCHAR(50),
    rule_name VARCHAR(150) NOT NULL,
    quality_dimension VARCHAR(50),
    severity VARCHAR(20),
    validation_status VARCHAR(20) NOT NULL,
    issue_description TEXT,
    execution_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_customer_dq_customer
ON master_data.customer_dq_results(customer_id);

CREATE INDEX IF NOT EXISTS idx_customer_dq_status
ON master_data.customer_dq_results(validation_status);
