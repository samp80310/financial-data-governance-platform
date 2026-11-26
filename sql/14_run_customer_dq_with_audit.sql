
-- ==========================================================
-- File: 14_run_customer_dq_with_audit.sql
-- Purpose: Automated DQ Validation with Execution Tracking
-- ==========================================================

DO $$
DECLARE
    v_execution_id BIGINT;
BEGIN

    -- 1. Create a new execution audit record
    INSERT INTO master_data.dq_execution_audit
    (
        execution_name,
        execution_status,
        execution_message
    )
    VALUES
    (
        'CUSTOMER_MASTER_DQ_VALIDATION',
        'RUNNING',
        'Customer master data quality validation started'
    )
    RETURNING execution_id INTO v_execution_id;


    -- 2. Execute all four validation rules
    INSERT INTO master_data.customer_dq_results
    (
        customer_id,
        rule_name,
        quality_dimension,
        severity,
        validation_status,
        issue_description,
        execution_id
    )
    SELECT
        c.customer_id,
        r.rule_name,
        r.quality_dimension,
        r.severity,
        CASE WHEN r.is_valid THEN 'PASS' ELSE 'FAIL' END,
        r.issue_description,
        v_execution_id
    FROM master_data.customer_master c

    CROSS JOIN LATERAL
    (
        VALUES

        (
            'CUSTOMER_NAME_REQUIRED',
            'COMPLETENESS',
            'HIGH',
            (c.customer_name IS NOT NULL
             AND TRIM(c.customer_name) <> ''),
            CASE
                WHEN c.customer_name IS NULL
                  OR TRIM(c.customer_name) = ''
                THEN 'Customer name is missing'
                ELSE 'Customer name is valid'
            END
        ),

        (
            'CUSTOMER_EMAIL_VALID',
            'VALIDITY',
            'HIGH',
            (
                c.email IS NOT NULL
                AND TRIM(c.email) <> ''
                AND c.email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
            ),
            CASE
                WHEN c.email IS NULL OR TRIM(c.email) = ''
                THEN 'Email address is missing'
                WHEN c.email !~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
                THEN 'Invalid email format'
                ELSE 'Email address is valid'
            END
        ),

        (
            'CUSTOMER_PHONE_REQUIRED',
            'COMPLETENESS',
            'MEDIUM',
            (
                c.phone_number IS NOT NULL
                AND TRIM(c.phone_number) <> ''
            ),
            CASE
                WHEN c.phone_number IS NULL
                  OR TRIM(c.phone_number) = ''
                THEN 'Phone number is missing'
                ELSE 'Phone number is available'
            END
        ),

        (
            'CUSTOMER_STATUS_VALID',
            'VALIDITY',
            'HIGH',
            (
                c.customer_status IN ('ACTIVE', 'INACTIVE')
            ),
            CASE
                WHEN c.customer_status IS NULL
                  OR c.customer_status NOT IN ('ACTIVE', 'INACTIVE')
                THEN 'Invalid customer status'
                ELSE 'Customer status is valid'
            END
        )

    ) AS r
    (
        rule_name,
        quality_dimension,
        severity,
        is_valid,
        issue_description
    );


    -- 3. Update execution audit statistics
    UPDATE master_data.dq_execution_audit
    SET
        total_records = (
            SELECT COUNT(*)
            FROM master_data.customer_master
        ),

        total_checks = (
            SELECT COUNT(*)
            FROM master_data.customer_dq_results
            WHERE execution_id = v_execution_id
        ),

        passed_checks = (
            SELECT COUNT(*)
            FROM master_data.customer_dq_results
            WHERE execution_id = v_execution_id
              AND validation_status = 'PASS'
        ),

        failed_checks = (
            SELECT COUNT(*)
            FROM master_data.customer_dq_results
            WHERE execution_id = v_execution_id
              AND validation_status = 'FAIL'
        ),

        execution_status = 'COMPLETED',
        completed_at = CURRENT_TIMESTAMP,
        execution_message = 'Customer data quality validation completed'

    WHERE execution_id = v_execution_id;


    RAISE NOTICE 'DQ execution completed. Execution ID: %',
        v_execution_id;

END $$;
