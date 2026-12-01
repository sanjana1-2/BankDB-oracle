# BankDB — Oracle Banking Management System

BankDB is a standalone, portfolio-ready banking database example built for
Oracle Database 23ai Free, Oracle SQL, PL/SQL, and Oracle SQL Developer. It
models fictional customers, accounts, branches, employees, transactions, and
loans. It does not depend on the CivicAI project or any other application.

> **Database safety:** These scripts create schema objects and insert data.
> Use a new, dedicated Oracle schema in a local Oracle 23ai Free database.
> Review the scripts before running them. No script is run by this project
> setup, and you should not run them against an existing or production schema.

## Features

- Relational schema with primary/foreign keys, unique and check constraints.
- PL/SQL customer registration, account opening, deposits, withdrawals, and
  atomic transfers.
- Row-level locking (`SELECT ... FOR UPDATE`), sufficient-funds checks, paired
  transfer ledger entries, and rollback on failure.
- Customer search and date-range account statements.
- Balance and customer deposit functions, packages, triggers, and named errors.
- Views, indexes, joins, aggregates, subqueries, analytic functions, and an
  `EXPLAIN PLAN` example.
- Branch, account, customer, transaction, and loan reports.
- Fictional seed data: 50 customers, 10 branches, 20 employees, 60 accounts,
  15 loans, and 140 ledger entries.
- A smoke-test script for expected success and failure cases.

## Project layout

```text
BankDB/
├── sql/
│   ├── 01_tables.sql
│   ├── 02_constraints.sql
│   ├── 03_sequences.sql
│   ├── 04_sample_data.sql
│   ├── 05_queries.sql
│   ├── 06_views.sql
│   ├── 07_indexes.sql
│   └── 08_smoke_tests.sql
├── plsql/
│   ├── exceptions.sql
│   ├── functions.sql
│   ├── packages.sql
│   ├── procedures.sql
│   └── triggers.sql
├── reports/
│   └── banking_reports.sql
├── docs/
│   ├── ER_DIAGRAM.md
│   └── ORACLE_CONCEPTS.md
└── README.md
```

## Schema overview

| Table | Purpose |
| --- | --- |
| `CUSTOMERS` | Fictional customer identity and contact information |
| `BRANCHES` | Branch locations |
| `EMPLOYEES` | Branch employees |
| `ACCOUNTS` | Customer-owned bank accounts and current balances |
| `TRANSACTIONS` | Append-only deposit, withdrawal, and transfer ledger |
| `LOANS` | Customer loans, principal, status, and remaining balance |

`ACCOUNTS.balance` is the current balance maintained by the banking package.
Transaction amounts are always positive; `transaction_type` records the
direction. Transfers have two rows, `TRANSFER_OUT` and `TRANSFER_IN`, with
reciprocal account IDs and the same `reference_id`. The sample ledger is
consistent with the seeded account balances.

See [the ER diagram](docs/ER_DIAGRAM.md) and [Oracle concepts guide](docs/ORACLE_CONCEPTS.md)
for relationships and beginner-friendly explanations of the database features.

## Prerequisites

1. Install Oracle Database 23ai Free and Oracle SQL Developer.
2. Start the local database and connect SQL Developer to the intended pluggable
   database (the typical Free PDB service is `FREEPDB1`; verify your install).
3. Use a new, dedicated schema/user with permission to create tables, sequences,
   procedures, functions, packages, views, and triggers. If needed, have your
   local database administrator provision that user. Do not use a production
   account.
4. Open this project's scripts in SQL Developer. Replace no credentials inside
   these project files; connection details belong in SQL Developer.

## Installation in SQL Developer

Connect as the dedicated schema owner. For each file below, open it in a
SQL Worksheet and choose **Run Script (F5)**. Run each script to completion
before moving to the next:

1. `sql/01_tables.sql`
2. `sql/02_constraints.sql`
3. `sql/03_sequences.sql`
4. `plsql/exceptions.sql`
5. `plsql/triggers.sql`
6. `plsql/packages.sql`
7. `plsql/functions.sql`
8. `plsql/procedures.sql`
9. `sql/04_sample_data.sql`
10. `sql/06_views.sql`
11. `sql/07_indexes.sql`

The sample-data script invokes only SQL/PL/SQL in the schema; it does not
connect to an external system. It inserts fictional rows and commits them.
These are one-time setup scripts for a clean schema, not migration scripts:
do not rerun table creation or seed scripts in an already populated schema.

## Running examples and tests

- Run `sql/05_queries.sql` to see joins, grouping, a subquery, aggregates,
  ranking, and a query plan.
- Run `reports/banking_reports.sql` for the requested banking summaries.
- Run `sql/08_smoke_tests.sql` once after installation to verify registration,
  account creation, deposit, withdrawal, transfer, insufficient-funds rollback,
  invalid-account handling, the nonnegative-balance constraint, and the ledger
  immutability trigger. It commits its test customer, accounts, and successful
  test operations.
- To search, execute `pr_search_customer` with a text fragment and a
  `SYS_REFCURSOR` output in SQL Developer's PL/SQL runner.
- To generate a statement, execute `pr_account_statement` with an account ID,
  start date, end date, and cursor output.
- To demonstrate an explicit cursor, run this with `SET SERVEROUTPUT ON`:

  ```sql
  BEGIN
      pr_print_branch_accounts(1);
  END;
  /
  ```

Example banking API call from a SQL Worksheet (select **Run Script / F5**):

```sql
BEGIN
    pkg_banking.deposit(1, 25.00, 'Example deposit');
END;
/
```

Use the account ID, not the public account number, for package operations.
The routines commit successful operations and roll back failed operations;
therefore, call them as standalone transactions. Do not embed them in a larger
transaction whose commit/rollback you expect to control yourself.

`EXPLAIN PLAN` requires Oracle's `PLAN_TABLE`. If the example reports that the
table is missing, ask the local DBA to install the Oracle plan table utility
for the database, then rerun the `EXPLAIN PLAN` and `DBMS_XPLAN.DISPLAY` lines.
The displayed plan is an estimate, not a performance guarantee.

## Banking operation behavior

- Deposits and withdrawals lock the target account and append a ledger row.
- Transfers lock both account rows in ascending account-ID order. This reduces
  deadlock risk when two transfers run in opposite directions. The procedure
  validates account status and funds, updates both balances, and inserts both
  ledger entries before one commit.
- Failures roll back the operation and raise an Oracle error. Check
  `pkg_banking_errors` for the named banking error codes.
- The transaction trigger disallows update/delete of posted ledger rows.
  Corrections should be represented by new compensating entries in a
  production-grade extension.

This is an educational portfolio project, not a production banking platform.
Real financial systems require additional controls such as authentication,
authorization, audit retention, regulatory compliance, operational monitoring,
and independent security review.
