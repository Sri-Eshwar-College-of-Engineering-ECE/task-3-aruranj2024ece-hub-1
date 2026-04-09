-- Create tables with optimized data types and indexes
CREATE TABLE customers (
    customer_id BIGSERIAL PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    status CHAR(1) DEFAULT 'A',
    tier SMALLINT DEFAULT 1,
    created_date DATE DEFAULT CURRENT_DATE
);

CREATE TABLE accounts (
    account_id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT REFERENCES customers(customer_id),
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    version INTEGER DEFAULT 0, -- For optimistic locking
    last_transaction_id BIGINT DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE transactions (
    transaction_id BIGSERIAL PRIMARY KEY,
    account_id BIGINT REFERENCES accounts(account_id),
    transaction_type VARCHAR(10) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    balance_after DECIMAL(12,2) NOT NULL,
    reference VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE daily_summary (
    summary_id BIGSERIAL PRIMARY KEY,
    account_id BIGINT REFERENCES accounts(account_id),
    summary_date DATE NOT NULL,
    opening_balance DECIMAL(12,2) NOT NULL,
    closing_balance DECIMAL(12,2) NOT NULL,
    total_credits DECIMAL(12,2) DEFAULT 0,
    total_debits DECIMAL(12,2) DEFAULT 0,
    transaction_count INTEGER DEFAULT 0,
    UNIQUE(account_id, summary_date)
);

-- Create indexes for performance
CREATE INDEX idx_accounts_customer ON accounts(customer_id);
CREATE INDEX idx_transactions_account ON transactions(account_id);
CREATE INDEX idx_transactions_date ON transactions(created_at);
CREATE INDEX idx_daily_summary_date ON daily_summary(summary_date);

-- Insert optimized sample data
INSERT INTO customers (email, status, tier) VALUES
    ('john.doe@email.com', 'A', 3),
    ('jane.smith@email.com', 'A', 2),
    ('bob.wilson@email.com', 'A', 1),
    ('alice.brown@email.com', 'A', 2),
    ('charlie.davis@email.com', 'A', 1);

INSERT INTO accounts (customer_id, account_type, balance) VALUES
    (1, 'checking', 5000.00),
    (1, 'savings', 15000.00),
    (2, 'checking', 3500.00),
    (2, 'savings', 8500.00),
    (3, 'checking', 1200.00),
    (4, 'checking', 7800.00),
    (4, 'savings', 22000.00),
    (5, 'checking', 4300.00);

-- Insert transactions with balance tracking
INSERT INTO transactions (account_id, transaction_type, amount, balance_after, reference) VALUES
    (1, 'credit', 1000.00, 6000.00, 'deposit_001'),
    (1, 'debit', 250.00, 5750.00, 'withdrawal_001'),
    (1, 'credit', 500.00, 6250.00, 'transfer_001'),
    (2, 'credit', 2000.00, 17000.00, 'deposit_002'),
    (3, 'debit', 100.00, 3400.00, 'payment_001'),
    (3, 'credit', 1500.00, 4900.00, 'deposit_003'),
    (4, 'credit', 3000.00, 11500.00, 'transfer_002'),
    (5, 'debit', 200.00, 1000.00, 'atm_001'),
    (6, 'credit', 2500.00, 10300.00, 'deposit_004'),
    (7, 'debit', 500.00, 21500.00, 'withdrawal_002');

-- Update account balances and versions (optimistic locking simulation)
UPDATE accounts SET 
    balance = 6250.00, 
    version = version + 1,
    last_transaction_id = 3
WHERE account_id = 1;

UPDATE accounts SET 
    balance = 17000.00, 
    version = version + 1,
    last_transaction_id = 4
WHERE account_id = 2;

UPDATE accounts SET 
    balance = 4900.00, 
    version = version + 1,
    last_transaction_id = 6
WHERE account_id = 3;

UPDATE accounts SET 
    balance = 11500.00, 
    version = version + 1,
    last_transaction_id = 7
WHERE account_id = 4;

UPDATE accounts SET 
    balance = 1000.00, 
    version = version + 1,
    last_transaction_id = 8
WHERE account_id = 5;

UPDATE accounts SET 
    balance = 10300.00, 
    version = version + 1,
    last_transaction_id = 9
WHERE account_id = 6;

UPDATE accounts SET 
    balance = 21500.00, 
    version = version + 1,
    last_transaction_id = 10
WHERE account_id = 7;

-- Insert daily summaries
INSERT INTO daily_summary (account_id, summary_date, opening_balance, closing_balance, total_credits, total_debits, transaction_count) VALUES
    (1, CURRENT_DATE, 5000.00, 6250.00, 1500.00, 250.00, 3),
    (2, CURRENT_DATE, 15000.00, 17000.00, 2000.00, 0.00, 1),
    (3, CURRENT_DATE, 3500.00, 4900.00, 1500.00, 100.00, 2),
    (4, CURRENT_DATE, 8500.00, 11500.00, 3000.00, 0.00, 1),
    (5, CURRENT_DATE, 1200.00, 1000.00, 0.00, 200.00, 1),
    (6, CURRENT_DATE, 7800.00, 10300.00, 2500.00, 0.00, 1),
    (7, CURRENT_DATE, 22000.00, 21500.00, 0.00, 500.00, 1);

-- Display all tables
SELECT '=== CUSTOMERS TABLE ===' AS table_header;
SELECT * FROM customers;

SELECT '=== ACCOUNTS TABLE ===' AS table_header;
SELECT * FROM accounts;

SELECT '=== TRANSACTIONS TABLE ===' AS table_header;
SELECT * FROM transactions ORDER BY transaction_id;

SELECT '=== DAILY_SUMMARY TABLE ===' AS table_header;
SELECT * FROM daily_summary ORDER BY account_id, summary_date;

-- Performance optimization demo: Aggregated query using indexes
SELECT '=== ACCOUNT SUMMARY WITH OPTIMIZED QUERY ===' AS table_header;
SELECT 
    c.customer_id,
    c.email,
    a.account_id,
    a.account_type,
    a.balance,
    COUNT(t.transaction_id) AS transaction_count,
    SUM(CASE WHEN t.transaction_type = 'credit' THEN t.amount ELSE 0 END) AS total_credits,
    SUM(CASE WHEN t.transaction_type = 'debit' THEN t.amount ELSE 0 END) AS total_debits
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.email, a.account_id, a.account_type, a.balance
ORDER BY c.customer_id, a.account_type;

-- Show daily performance metrics
SELECT '=== DAILY PERFORMANCE METRICS ===' AS table_header;
SELECT 
    summary_date,
    COUNT(DISTINCT account_id) AS active_accounts,
    SUM(transaction_count) AS total_transactions,
    SUM(total_credits) AS system_credits,
    SUM(total_debits) AS system_debits,
    SUM(closing_balance - opening_balance) AS net_flow
FROM daily_summary
GROUP BY summary_date
ORDER BY summary_date;

-- Demonstrate optimistic locking simulation
SELECT '=== OPTIMISTIC LOCKING EXAMPLE ===' AS table_header;
SELECT 
    account_id,
    balance,
    version,
    last_transaction_id
FROM accounts
WHERE account_id = 1;