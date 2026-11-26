
-- =====================================================
-- File: 13_create_dq_execution_audit.sql
-- Purpose: Track Data Quality Execution History
-- =====================================================

CREATE TABLE IF NOT EXISTS master_data.dq_execution_audit
(
    execution_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    execution_name VARCHAR(150) NOT NULL,
    execution_status VARCHAR(30) NOT NULL,
    total_records INTEGER DEFAULT 0,
    total_checks INTEGER DEFAULT 0,
    passed_checks INTEGER DEFAULT 0,
    failed_checks INTEGER DEFAULT 0,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    execution_message TEXT
);

-- Connect individual validation results to executions

ALTER TABLE master_data.customer_dq_results
ADD COLUMN IF NOT EXISTS execution_id BIGINT;

ALTER TABLE master_data.customer_dq_results
ADD CONSTRAINT fk_customer_dq_execution
FOREIGN KEY (execution_id)
REFERENCES master_data.dq_execution_audit(execution_id);
