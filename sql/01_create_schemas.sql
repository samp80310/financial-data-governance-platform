-- Financial Data Management & Governance Platform
-- Database schema initialization

CREATE SCHEMA IF NOT EXISTS raw;

CREATE SCHEMA IF NOT EXISTS staging;

CREATE SCHEMA IF NOT EXISTS master;

CREATE SCHEMA IF NOT EXISTS governance;

CREATE SCHEMA IF NOT EXISTS analytics;

-- Verify created schemas

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN (
    'raw',
    'staging',
    'master',
    'governance',
    'analytics'
)
ORDER BY schema_name;