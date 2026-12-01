CREATE INDEX ix_accounts_customer ON accounts (customer_id);
CREATE INDEX ix_accounts_branch ON accounts (branch_id);
CREATE INDEX ix_transactions_history ON transactions (account_id, created_at);
CREATE INDEX ix_transactions_reference ON transactions (reference_id);
CREATE INDEX ix_loans_customer_status ON loans (customer_id, status);
CREATE INDEX ix_employees_branch ON employees (branch_id);
