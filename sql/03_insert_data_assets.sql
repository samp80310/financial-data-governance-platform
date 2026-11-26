INSERT INTO governance.data_asset_register (
    asset_name,
    asset_description,
    source_system,
    database_name,
    schema_name,
    table_name,
    business_owner,
    technical_owner,
    data_classification,
    update_frequency
)
VALUES
(
    'Customer Master',
    'Central customer information including name, contact details and customer identification.',
    'Core Banking',
    'core_banking_db',
    'customer',
    'customers',
    'Customer Operations',
    'Data Engineering',
    'Confidential',
    'Daily'
),
(
    'Account Details',
    'Bank account information including account number, account type and account status.',
    'Core Banking',
    'core_banking_db',
    'account',
    'accounts',
    'Banking Operations',
    'Data Engineering',
    'Confidential',
    'Daily'
),
(
    'Loan Records',
    'Loan applications, approved amounts, outstanding balances and repayment information.',
    'Loan Management',
    'loan_db',
    'loans',
    'loan_accounts',
    'Credit Department',
    'Data Engineering',
    'Highly Confidential',
    'Daily'
),
(
    'Bank Transactions',
    'Customer financial transactions including deposits, withdrawals and transfers.',
    'Transaction System',
    'transactions_db',
    'payments',
    'transactions',
    'Finance Department',
    'Data Engineering',
    'Highly Confidential',
    'Hourly'
);