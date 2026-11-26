CREATE TABLE IF NOT EXISTS governance.data_quality_rules (
    rule_id SERIAL PRIMARY KEY,
    rule_name VARCHAR(150) NOT NULL,
    asset_name VARCHAR(150) NOT NULL,
    column_name VARCHAR(150) NOT NULL,
    quality_dimension VARCHAR(50) NOT NULL,
    rule_description TEXT NOT NULL,
    severity VARCHAR(20) DEFAULT 'HIGH',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);