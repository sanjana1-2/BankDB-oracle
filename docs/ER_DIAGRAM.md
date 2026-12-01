# BankDB entity-relationship diagram

```mermaid
erDiagram
    BRANCHES ||--o{ EMPLOYEES : employs
    BRANCHES ||--o{ ACCOUNTS : hosts
    BRANCHES ||--o{ LOANS : issues
    EMPLOYEES o|--o{ LOANS : manages
    CUSTOMERS ||--o{ ACCOUNTS : owns
    CUSTOMERS ||--o{ LOANS : borrows
    ACCOUNTS ||--o{ TRANSACTIONS : records
    ACCOUNTS o|--o{ TRANSACTIONS : "is related to"

    BRANCHES {
        NUMBER branch_id PK
        VARCHAR2 branch_code UK
        VARCHAR2 branch_name
        VARCHAR2 city
    }
    EMPLOYEES {
        NUMBER employee_id PK
        NUMBER branch_id FK
        VARCHAR2 email UK
        VARCHAR2 job_title
    }
    CUSTOMERS {
        NUMBER customer_id PK
        VARCHAR2 email UK
        VARCHAR2 phone UK
        VARCHAR2 first_name
        VARCHAR2 last_name
    }
    ACCOUNTS {
        NUMBER account_id PK
        NUMBER customer_id FK
        NUMBER branch_id FK
        NUMBER account_number UK
        NUMBER balance
        VARCHAR2 account_type
    }
    TRANSACTIONS {
        NUMBER transaction_id PK
        NUMBER account_id FK
        NUMBER related_account_id FK
        NUMBER reference_id
        NUMBER amount
        VARCHAR2 transaction_type
    }
    LOANS {
        NUMBER loan_id PK
        NUMBER customer_id FK
        NUMBER branch_id FK
        NUMBER employee_id FK
        NUMBER principal_amount
        NUMBER remaining_balance
    }
```

An account belongs to one customer and one branch. Transactions are ledger rows
for one account; the optional related account connects the two sides of a
transfer. A shared `reference_id` pairs transfer-out and transfer-in rows.
