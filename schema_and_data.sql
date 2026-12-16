-- 1. Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    kyc_status VARCHAR(20) DEFAULT 'PENDING', -- VERIFIED, PENDING, REJECTED
    created_at DATE
);

-- 2. Loan Accounts Table
CREATE TABLE loan_accounts (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    loan_type VARCHAR(50), -- Home, Personal, Collateral
    principal_amount DECIMAL(12, 2),
    loan_status VARCHAR(20), -- ACTIVE, CLOSED, ON_HOLD
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 3. Payment Transactions Table (Where most L1 support tickets happen)
CREATE TABLE transactions (
    txn_id VARCHAR(20) PRIMARY KEY,
    loan_id INT,
    amount DECIMAL(10, 2),
    txn_status VARCHAR(20), -- SUCCESS, FAILED, PENDING
    error_code VARCHAR(20),
    txn_timestamp TIMESTAMP,
    FOREIGN KEY (loan_id) REFERENCES loan_accounts(loan_id)
);

-- 4. L1 Support Tickets Table
CREATE TABLE support_tickets (
    ticket_id INT PRIMARY KEY,
    customer_id INT,
    txn_id VARCHAR(20),
    issue_category VARCHAR(50),
    priority VARCHAR(10), -- P1, P2, P3
    ticket_status VARCHAR(20), -- OPEN, ESCALATED_L2, RESOLVED
    assigned_to VARCHAR(50),
    created_at TIMESTAMP
);

-- Insert Realistic Production Data
INSERT INTO customers VALUES
(101, 'Amit Sharma', 'amit@example.com', 'VERIFIED', '2026-01-10'),
(102, 'Priya Nair', 'priya@example.com', 'PENDING', '2026-02-15'),
(103, 'Rohan Desai', 'rohan@example.com', 'VERIFIED', '2026-03-01'),
(104, 'Sneha Patil', 'sneha@example.com', 'REJECTED', '2026-04-12');

INSERT INTO loan_accounts VALUES
(5001, 101, 'Collateral', 500000.00, 'ACTIVE'),
(5002, 102, 'Personal', 150000.00, 'ON_HOLD'),
(5003, 103, 'Home', 2500000.00, 'ACTIVE'),
(5004, 104, 'Personal', 100000.00, 'ON_HOLD');

INSERT INTO transactions VALUES
('TXN901', 5001, 12500.00, 'SUCCESS', NULL, '2026-12-15 10:05:00'),
('TXN902', 5001, 12500.00, 'SUCCESS', NULL, '2026-12-15 10:05:12'), -- Duplicate payment!
('TXN903', 5002, 5000.00, 'FAILED', 'ERR_KYC_403', '2026-12-15 11:20:00'),
('TXN904', 5003, 22000.00, 'PENDING', 'ERR_TIMEOUT', '2026-12-16 09:00:00'),
('TXN905', 5003, 22000.00, 'FAILED', 'ERR_GATEWAY', '2026-12-16 09:15:00');

INSERT INTO support_tickets VALUES
(1, 101, 'TXN902', 'Double EMI Debited', 'P1', 'ESCALATED_L2', 'L1_Agent_1', '2026-12-15 10:30:00'),
(2, 102, 'TXN903', 'Payment Blocked', 'P2', 'RESOLVED', 'L1_Agent_1', '2026-12-15 12:00:00'),
(3, 103, 'TXN904', 'Amount Deducted Status Pending', 'P1', 'OPEN', 'L1_Agent_2', '2026-12-16 09:30:00');