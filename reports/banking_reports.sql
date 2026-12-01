-- Current customer deposit balance held by the bank (closed accounts excluded).
SELECT NVL(SUM(balance), 0) AS total_bank_deposits
FROM accounts
WHERE status <> 'CLOSED';

-- Cumulative deposits recorded, excluding transfers between bank accounts.
SELECT NVL(SUM(amount), 0) AS total_deposits
FROM transactions
WHERE transaction_type = 'DEPOSIT';

-- Cumulative cash withdrawals; account-to-account transfers are not withdrawals.
SELECT NVL(SUM(amount), 0) AS total_withdrawals
FROM transactions
WHERE transaction_type = 'WITHDRAWAL';

-- Ten highest-balance accounts with owners and branch.
SELECT account_number, customer_name, branch_name, balance, balance_rank
FROM (
    SELECT a.account_number,
           c.first_name || ' ' || c.last_name AS customer_name,
           b.branch_name, a.balance,
           DENSE_RANK() OVER (ORDER BY a.balance DESC) AS balance_rank
    FROM accounts a
    JOIN customers c ON c.customer_id = a.customer_id
    JOIN branches b ON b.branch_id = a.branch_id
)
WHERE balance_rank <= 10
ORDER BY balance_rank, account_number;

-- Monthly transaction count and gross amount.
SELECT TRUNC(created_at, 'MM') AS transaction_month,
       COUNT(*) AS transaction_count,
       SUM(amount) AS gross_volume
FROM transactions
GROUP BY TRUNC(created_at, 'MM')
ORDER BY transaction_month;

-- Branch-wise active accounts and balances.
SELECT b.branch_id, b.branch_name,
       COUNT(a.account_id) AS account_count,
       NVL(SUM(a.balance), 0) AS total_account_balances,
       NVL(AVG(a.balance), 0) AS average_account_balance
FROM branches b
LEFT JOIN accounts a
    ON a.branch_id = b.branch_id
   AND a.status = 'ACTIVE'
GROUP BY b.branch_id, b.branch_name
ORDER BY total_account_balances DESC;

-- Customer-wise transaction history, newest first.
SELECT c.customer_id, c.first_name, c.last_name,
       a.account_number, t.transaction_type, t.amount,
       t.related_account_id, t.created_at
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
JOIN transactions t ON t.account_id = a.account_id
ORDER BY c.customer_id, t.created_at DESC;

-- Loan summary by type and status.
SELECT loan_type, status, COUNT(*) AS loan_count,
       SUM(principal_amount) AS original_principal,
       SUM(remaining_balance) AS remaining_balance,
       AVG(interest_rate) AS average_interest_rate
FROM loans
GROUP BY loan_type, status
ORDER BY loan_type, status;
