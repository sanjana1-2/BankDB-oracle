-- INNER JOIN: accounts with their customer and branch.
SELECT a.account_number, a.account_type, a.balance,
       c.first_name, c.last_name, b.branch_name
FROM accounts a
INNER JOIN customers c ON c.customer_id = a.customer_id
INNER JOIN branches b ON b.branch_id = a.branch_id
ORDER BY a.account_number;

-- LEFT JOIN: include customers even when they have no account.
SELECT c.customer_id, c.first_name, c.last_name, a.account_number, a.balance
FROM customers c
LEFT JOIN accounts a ON a.customer_id = c.customer_id
ORDER BY c.customer_id, a.account_number;

-- GROUP BY and HAVING: customers with at least two accounts.
SELECT c.customer_id, c.first_name, c.last_name,
       COUNT(a.account_id) AS account_count, SUM(a.balance) AS total_balance
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(a.account_id) >= 2
ORDER BY total_balance DESC;

-- Subquery: accounts whose balances exceed the overall average.
SELECT account_id, account_number, balance
FROM accounts
WHERE balance > (SELECT AVG(balance) FROM accounts)
ORDER BY balance DESC;

-- Aggregate functions: transaction count, volume, and average transaction size.
SELECT account_id, COUNT(*) AS transaction_count,
       SUM(amount) AS gross_transaction_volume, AVG(amount) AS average_amount
FROM transactions
GROUP BY account_id
ORDER BY gross_transaction_volume DESC;

-- Analytic function: rank balances without collapsing account rows.
SELECT account_id, account_number, balance,
       DENSE_RANK() OVER (ORDER BY balance DESC) AS balance_rank
FROM accounts
ORDER BY balance_rank, account_number;

-- Query plan: inspect the plan and predicates for a customer history lookup.
EXPLAIN PLAN SET STATEMENT_ID = 'BANKDB_HISTORY_LOOKUP' FOR
SELECT transaction_id, transaction_type, amount, created_at
FROM transactions
WHERE account_id = 1
  AND created_at >= SYSTIMESTAMP - INTERVAL '90' DAY
ORDER BY created_at DESC;

SELECT plan_table_output
FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'BANKDB_HISTORY_LOOKUP', 'BASIC +PREDICATE'));
