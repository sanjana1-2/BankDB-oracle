# Oracle SQL and PL/SQL concepts in BankDB

## Relational design and constraints

- A **table** stores one kind of record, such as a customer or account.
- A **primary key** uniquely identifies each row. A **foreign key** points to
  a row in another table, preventing orphaned accounts, transactions, and loans.
- **Unique constraints** prevent duplicate branch codes, account numbers, emails,
  and phone numbers. **Check constraints** restrict values such as account
  status, transaction type, positive amounts, and nonnegative balances.
- `NUMBER(p,s)` stores numeric values with precision `p` and decimal scale `s`;
  money is stored with two fractional digits. `VARCHAR2` stores bounded text.

## SQL features

- `INNER JOIN` returns rows that match in both tables. `LEFT JOIN` keeps every
  row from its left table, even when there is no matching right-side row.
- `GROUP BY` makes one result group for each chosen key. Aggregate functions
  such as `COUNT`, `SUM`, and `AVG` calculate values for each group. `HAVING`
  filters groups after aggregation; `WHERE` filters individual rows beforehand.
- A **subquery** is a query nested inside another query, such as comparing an
  account balance to the average balance.
- A **view** is a named query that can be queried like a table. It stores the
  query definition, not a second copy of the result rows.
- An **index** helps Oracle find rows using selected columns faster, at the
  cost of storage and extra work when those rows change.
- A **sequence** generates unique numeric values. Sequence values can have gaps;
  they are identifiers, not a transaction count.
- An **analytic function** such as `DENSE_RANK` calculates a value across a
  related set of rows while keeping each row in the output.
- `EXPLAIN PLAN` asks Oracle to show the planned operations for a query.
  `DBMS_XPLAN.DISPLAY` formats that plan. A plan is an estimate; compare it with
  runtime statistics when tuning real workloads.

## PL/SQL features

- **PL/SQL** is Oracle's procedural language. It adds variables, branching,
  loops, exceptions, and reusable program units to SQL.
- A **procedure** performs an operation. An `OUT` parameter can return a newly
  created ID or a `SYS_REFCURSOR` containing query results.
- A **function** returns one value and can be called from PL/SQL or SQL.
- A **package** groups related procedure and function declarations (the
  specification) with their implementations (the body).
- An **implicit cursor** is managed by Oracle for ordinary SQL statements.
  An **explicit cursor** is declared and controlled by the programmer when
  processing a query row by row. BankDB's `SYS_REFCURSOR` statements expose
  explicit result sets to clients, and `pr_print_branch_accounts` declares a
  cursor for row-by-row output. The package's ordinary DML statements use
  Oracle's implicit cursors. SQL reports demonstrate set-based processing,
  which is usually preferable for bulk work.
- A **trigger** runs automatically when its table event occurs. BankDB updates
  account timestamps and blocks edits to posted transaction ledger rows.
- An **exception** represents an error. BankDB raises named application errors
  for banking-rule failures and re-raises unexpected errors rather than hiding
  them.

## Transactions and concurrency

- `COMMIT` makes a transaction's changes permanent. `ROLLBACK` undoes pending
  changes.
- `SELECT ... FOR UPDATE` locks selected account rows so concurrent operations
  cannot both spend the same balance.
- Transfers lock both accounts in ascending ID order, verify both are active
  and the sender has funds, then update both balances and insert both ledger
  rows in one transaction. Any failure rolls the operation back.
- The banking package's mutating procedures own their transaction boundary:
  they commit on success and roll back on failure. Call them as standalone
  operations, not inside a larger caller-managed transaction.
