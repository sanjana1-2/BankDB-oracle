CREATE OR REPLACE VIEW vw_customer_accounts AS
SELECT c.customer_id, c.first_name, c.last_name, c.email,
       a.account_id, a.account_number, a.account_type, a.balance, a.status AS account_status,
       b.branch_id, b.branch_name, b.city
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
JOIN branches b ON b.branch_id = a.branch_id;

CREATE OR REPLACE VIEW vw_transaction_details AS
SELECT t.transaction_id, t.account_id, a.account_number,
       c.customer_id, c.first_name, c.last_name,
       t.related_account_id, t.transaction_type, t.amount,
       t.reference_id, t.description, t.created_at
FROM transactions t
JOIN accounts a ON a.account_id = t.account_id
JOIN customers c ON c.customer_id = a.customer_id;

CREATE OR REPLACE VIEW vw_branch_account_summary AS
SELECT b.branch_id, b.branch_code, b.branch_name, b.city,
       COUNT(a.account_id) AS account_count,
       NVL(SUM(a.balance), 0) AS total_deposits
FROM branches b
LEFT JOIN accounts a ON a.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_code, b.branch_name, b.city;
