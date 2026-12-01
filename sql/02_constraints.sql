ALTER TABLE branches ADD CONSTRAINT pk_branches PRIMARY KEY (branch_id);
ALTER TABLE branches ADD CONSTRAINT uq_branches_code UNIQUE (branch_code);

ALTER TABLE employees ADD CONSTRAINT pk_employees PRIMARY KEY (employee_id);
ALTER TABLE employees ADD CONSTRAINT uq_employees_email UNIQUE (email);
ALTER TABLE employees ADD CONSTRAINT fk_employees_branch
    FOREIGN KEY (branch_id) REFERENCES branches (branch_id);
ALTER TABLE employees ADD CONSTRAINT ck_employees_salary CHECK (salary >= 0);
ALTER TABLE employees ADD CONSTRAINT ck_employees_status
    CHECK (status IN ('ACTIVE', 'INACTIVE'));

ALTER TABLE customers ADD CONSTRAINT pk_customers PRIMARY KEY (customer_id);
ALTER TABLE customers ADD CONSTRAINT uq_customers_email UNIQUE (email);
ALTER TABLE customers ADD CONSTRAINT uq_customers_phone UNIQUE (phone);

ALTER TABLE accounts ADD CONSTRAINT pk_accounts PRIMARY KEY (account_id);
ALTER TABLE accounts ADD CONSTRAINT uq_accounts_number UNIQUE (account_number);
ALTER TABLE accounts ADD CONSTRAINT fk_accounts_customer
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id);
ALTER TABLE accounts ADD CONSTRAINT fk_accounts_branch
    FOREIGN KEY (branch_id) REFERENCES branches (branch_id);
ALTER TABLE accounts ADD CONSTRAINT ck_accounts_type
    CHECK (account_type IN ('CHECKING', 'SAVINGS', 'BUSINESS'));
ALTER TABLE accounts ADD CONSTRAINT ck_accounts_balance CHECK (balance >= 0);
ALTER TABLE accounts ADD CONSTRAINT ck_accounts_status
    CHECK (status IN ('ACTIVE', 'FROZEN', 'CLOSED'));

ALTER TABLE transactions ADD CONSTRAINT pk_transactions PRIMARY KEY (transaction_id);
ALTER TABLE transactions ADD CONSTRAINT fk_transactions_account
    FOREIGN KEY (account_id) REFERENCES accounts (account_id);
ALTER TABLE transactions ADD CONSTRAINT fk_transactions_related_account
    FOREIGN KEY (related_account_id) REFERENCES accounts (account_id);
ALTER TABLE transactions ADD CONSTRAINT ck_transactions_type
    CHECK (transaction_type IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER_OUT', 'TRANSFER_IN'));
ALTER TABLE transactions ADD CONSTRAINT ck_transactions_amount CHECK (amount > 0);

ALTER TABLE loans ADD CONSTRAINT pk_loans PRIMARY KEY (loan_id);
ALTER TABLE loans ADD CONSTRAINT fk_loans_customer
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id);
ALTER TABLE loans ADD CONSTRAINT fk_loans_branch
    FOREIGN KEY (branch_id) REFERENCES branches (branch_id);
ALTER TABLE loans ADD CONSTRAINT fk_loans_employee
    FOREIGN KEY (employee_id) REFERENCES employees (employee_id);
ALTER TABLE loans ADD CONSTRAINT ck_loans_type
    CHECK (loan_type IN ('PERSONAL', 'HOME', 'AUTO', 'BUSINESS'));
ALTER TABLE loans ADD CONSTRAINT ck_loans_principal CHECK (principal_amount > 0);
ALTER TABLE loans ADD CONSTRAINT ck_loans_balance
    CHECK (remaining_balance >= 0 AND remaining_balance <= principal_amount);
ALTER TABLE loans ADD CONSTRAINT ck_loans_interest
    CHECK (interest_rate >= 0 AND interest_rate <= 100);
ALTER TABLE loans ADD CONSTRAINT ck_loans_status
    CHECK (status IN ('PENDING', 'ACTIVE', 'PAID', 'DEFAULTED'));
