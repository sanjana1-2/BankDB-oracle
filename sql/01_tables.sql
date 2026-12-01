-- Create these objects in a dedicated Oracle 23ai schema.
CREATE TABLE branches (
    branch_id       NUMBER(10)       NOT NULL,
    branch_code     VARCHAR2(12)     NOT NULL,
    branch_name     VARCHAR2(100)    NOT NULL,
    city            VARCHAR2(80)     NOT NULL,
    address         VARCHAR2(200)    NOT NULL,
    phone           VARCHAR2(20),
    created_at      TIMESTAMP        DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE employees (
    employee_id     NUMBER(10)       NOT NULL,
    branch_id       NUMBER(10)       NOT NULL,
    first_name      VARCHAR2(60)     NOT NULL,
    last_name       VARCHAR2(60)     NOT NULL,
    email           VARCHAR2(254)    NOT NULL,
    job_title       VARCHAR2(80)     NOT NULL,
    hire_date       DATE             DEFAULT SYSDATE NOT NULL,
    salary          NUMBER(12,2)     NOT NULL,
    status          VARCHAR2(12)     DEFAULT 'ACTIVE' NOT NULL,
    created_at      TIMESTAMP        DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE customers (
    customer_id     NUMBER(10)       NOT NULL,
    first_name      VARCHAR2(60)     NOT NULL,
    last_name       VARCHAR2(60)     NOT NULL,
    email           VARCHAR2(254)    NOT NULL,
    phone           VARCHAR2(20)     NOT NULL,
    date_of_birth   DATE,
    address         VARCHAR2(250)    NOT NULL,
    created_at      TIMESTAMP        DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE accounts (
    account_id      NUMBER(10)       NOT NULL,
    customer_id     NUMBER(10)       NOT NULL,
    branch_id       NUMBER(10)       NOT NULL,
    account_number  NUMBER(12)       NOT NULL,
    account_type    VARCHAR2(12)     NOT NULL,
    balance         NUMBER(19,2)     DEFAULT 0 NOT NULL,
    status          VARCHAR2(12)     DEFAULT 'ACTIVE' NOT NULL,
    opened_at       TIMESTAMP        DEFAULT SYSTIMESTAMP NOT NULL,
    updated_at      TIMESTAMP        DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE transactions (
    transaction_id      NUMBER(12)       NOT NULL,
    account_id          NUMBER(10)       NOT NULL,
    related_account_id  NUMBER(10),
    transaction_type    VARCHAR2(20)     NOT NULL,
    amount              NUMBER(19,2)     NOT NULL,
    reference_id        NUMBER(12),
    description         VARCHAR2(250),
    created_at          TIMESTAMP        DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE loans (
    loan_id             NUMBER(10)       NOT NULL,
    customer_id         NUMBER(10)       NOT NULL,
    branch_id           NUMBER(10)       NOT NULL,
    employee_id         NUMBER(10),
    loan_type           VARCHAR2(20)     NOT NULL,
    principal_amount    NUMBER(19,2)     NOT NULL,
    remaining_balance   NUMBER(19,2)     NOT NULL,
    interest_rate       NUMBER(5,2)      NOT NULL,
    status              VARCHAR2(12)     DEFAULT 'PENDING' NOT NULL,
    opened_at           DATE             DEFAULT SYSDATE NOT NULL,
    due_date            DATE,
    created_at          TIMESTAMP        DEFAULT SYSTIMESTAMP NOT NULL
);
