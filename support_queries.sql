-- Query 1: Root Cause Check for Failed Transactions (Joining 3 Tables)
-- Scenario: Find why customer payments failed and check if their KYC is blocking the loan.
SELECT 
    t.txn_id,
    c.full_name,
    c.kyc_status,
    l.loan_id,
    l.loan_status,
    t.error_code
FROM transactions t
JOIN loan_accounts l ON t.loan_id = l.loan_id
JOIN customers c ON l.customer_id = c.customer_id
WHERE t.txn_status = 'FAILED';

-- Query 2: Detect Duplicate EMI Payments on the Same Day (Classic BFSI Ticket)
SELECT 
    loan_id,
    amount,
    txn_timestamp::DATE AS txn_date,
    COUNT(*) AS duplicate_count
FROM transactions
WHERE txn_status = 'SUCCESS'
GROUP BY loan_id, amount, txn_timestamp::DATE
HAVING COUNT(*) > 1;

-- Query 3: Track Open High-Priority (P1) Tickets & Affected Transactions
SELECT 
    st.ticket_id,
    st.issue_category,
    c.full_name,
    t.txn_id,
    t.amount,
    t.txn_status,
    t.error_code
FROM support_tickets st
JOIN customers c ON st.customer_id = c.customer_id
LEFT JOIN transactions t ON st.txn_id = t.txn_id
WHERE st.ticket_status = 'OPEN' AND st.priority = 'P1';

-- Query 4: Find Active Loan Customers Who Have NEVER Made a Successful Payment
SELECT 
    c.customer_id,
    c.full_name,
    l.loan_id
FROM customers c
JOIN loan_accounts l ON c.customer_id = l.customer_id
LEFT JOIN transactions t ON l.loan_id = t.loan_id AND t.txn_status = 'SUCCESS'
WHERE l.loan_status = 'ACTIVE' AND t.txn_id IS NULL;

-- Query 5: Error Code Summary Report for L2 Escalation Handover
SELECT 
    error_code,
    COUNT(*) AS failure_count,
    SUM(amount) AS impacted_amount
FROM transactions
WHERE txn_status IN ('FAILED', 'PENDING')
GROUP BY error_code
ORDER BY failure_count DESC;

-- Query 6: Safe Data Fix Using Transaction Control (Never update without ROLLBACK safety)
BEGIN;

-- Verify record first:
SELECT * FROM support_tickets WHERE ticket_id = 3;

UPDATE support_tickets 
SET ticket_status = 'ESCALATED_L2' 
WHERE ticket_id = 3 AND ticket_status = 'OPEN';

-- Inspect the updated row before committing:
SELECT * FROM support_tickets WHERE ticket_id = 3;

-- Run COMMIT to save permanently, or ROLLBACK to undo if anything looks wrong:
COMMIT;