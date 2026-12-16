# BFSI Loan & Transaction Support Incident Resolution System

A relational SQL project simulating **L1 Application & Production Support** workflows in a Banking, Financial Services, and Insurance (BFSI) lending environment. This project demonstrates how an L1 Support Executive investigates customer payment tickets, identifies root causes across relational tables, generates L2 escalation reports, and performs safe transaction-controlled updates.

---

## Database Schema Overview

The database (`bfsi_support_db`) models four core entities involved in loan servicing and incident management:

| Table Name | Purpose | Key Columns |
| :--- | :--- | :--- |
| **`customers`** | Stores borrower details and KYC verification status. | `customer_id` (PK), `full_name`, `email`, `kyc_status`, `created_at` |
| **`loan_accounts`** | Tracks active, closed, or held loan accounts linked to customers. | `loan_id` (PK), `customer_id` (FK), `loan_type`, `principal_amount`, `loan_status` |
| **`transactions`** | Logs EMI payment attempts, status codes, and gateway errors. | `txn_id` (PK), `loan_id` (FK), `amount`, `txn_status`, `error_code`, `txn_timestamp` |
| **`support_tickets`** | Captures L1 support incidents, priority levels (`P1`–`P3`), and escalation states. | `ticket_id` (PK), `customer_id`, `txn_id`, `issue_category`, `priority`, `ticket_status` |

---

## L1 Support Scenarios & Diagnostic Queries

1. **Failed Transaction Root-Cause Check (`INNER JOIN`)**  
   Joins `transactions`, `loan_accounts`, and `customers` to verify whether a failed EMI payment was triggered by a `PENDING`/`REJECTED` KYC status or a payment gateway timeout.
2. **Duplicate EMI Debit Detection (`GROUP BY` & `HAVING`)**  
   Identifies multiple `SUCCESS` transactions of the exact same amount on the same loan account within the same date—a critical P1 BFSI billing incident.
3. **High-Priority (`P1`) Open Ticket Triage (`LEFT JOIN`)**  
   Retrieves all unresolved `P1` tickets along with borrower details and transaction error codes for immediate L1 investigation.
4. **Zero-Payment Active Loan Audit (`LEFT JOIN ... IS NULL`)**  
   Identifies borrowers with `ACTIVE` loan accounts who have not completed any successful EMI transactions.
5. **L2 Escalation Error Summary (`IN`, `COUNT`, `SUM`)**  
   Aggregates `FAILED` and `PENDING` transactions by `error_code` to quantify total failed attempts and impacted financial amounts for L2 engineering handovers.
6. **Transaction-Safe Status Update (`START TRANSACTION` / `COMMIT`)**  
   Demonstrates production database safety by wrapping ticket status updates inside explicit transaction blocks to prevent accidental data corruption.

---

## Project Structure

```text
bfsi-l1-support-sql/
├── 01_schema_and_data.sql   # Database creation, 4-table DDL schema, and realistic incident seed data
├── 02_support_queries.sql   # 6 L1 production support diagnostic and escalation SQL queries
└── README.md                # Project documentation and schema overview