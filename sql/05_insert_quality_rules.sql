INSERT INTO governance.data_quality_rules (
    rule_name,
    asset_name,
    column_name,
    quality_dimension,
    rule_description,
    severity
)
VALUES
(
    'Customer ID Not Null',
    'Customer Master',
    'customer_id',
    'Completeness',
    'Customer ID must not be NULL or empty.',
    'CRITICAL'
),
(
    'Customer Email Valid',
    'Customer Master',
    'email',
    'Validity',
    'Customer email must follow a valid email format.',
    'HIGH'
),
(
    'Customer Phone Not Null',
    'Customer Master',
    'phone',
    'Completeness',
    'Customer phone number must be provided.',
    'MEDIUM'
),
(
    'Account Number Unique',
    'Account Details',
    'account_number',
    'Uniqueness',
    'Each account number must be unique.',
    'CRITICAL'
),
(
    'Account Status Valid',
    'Account Details',
    'account_status',
    'Validity',
    'Account status must be ACTIVE, INACTIVE or CLOSED.',
    'HIGH'
),
(
    'Transaction Amount Positive',
    'Bank Transactions',
    'transaction_amount',
    'Validity',
    'Transaction amount must be greater than zero.',
    'CRITICAL'
),
(
    'Transaction ID Unique',
    'Bank Transactions',
    'transaction_id',
    'Uniqueness',
    'Every transaction ID must be unique.',
    'CRITICAL'
),
(
    'Transaction Date Not Future',
    'Bank Transactions',
    'transaction_date',
    'Validity',
    'Transaction date must not be in the future.',
    'HIGH'
);