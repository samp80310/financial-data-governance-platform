
CREATE TABLE IF NOT EXISTS governance.data_quality_results (
    result_id SERIAL PRIMARY KEY,
    rule_id INTEGER REFERENCES governance.data_quality_rules(rule_id),
    asset_name VARCHAR(150) NOT NULL,
    column_name VARCHAR(150),
    quality_dimension VARCHAR(50),
    total_records INTEGER DEFAULT 0,
    failed_records INTEGER DEFAULT 0,
    passed_records INTEGER DEFAULT 0,
    execution_status VARCHAR(20),
    execution_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    failure_details TEXT
);
