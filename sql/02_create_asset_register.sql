CREATE TABLE IF NOT EXISTS governance.data_asset_register (
    asset_id SERIAL PRIMARY KEY,
    asset_name VARCHAR(150) NOT NULL,
    asset_description TEXT,
    source_system VARCHAR(100) NOT NULL,
    database_name VARCHAR(100),
    schema_name VARCHAR(100),
    table_name VARCHAR(150),
    business_owner VARCHAR(150),
    technical_owner VARCHAR(150),
    data_classification VARCHAR(50),
    update_frequency VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);