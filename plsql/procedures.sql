CREATE OR REPLACE PROCEDURE pr_search_customer(
    p_search   IN  VARCHAR2,
    p_results  OUT SYS_REFCURSOR
) AS
    l_search VARCHAR2(254) := LOWER(TRIM(p_search));
BEGIN
    IF l_search IS NULL THEN
        RAISE_APPLICATION_ERROR(-20020, 'Provide a name, email, or phone fragment to search.');
    END IF;

    OPEN p_results FOR
        SELECT customer_id, first_name, last_name, email, phone, address, created_at
        FROM customers
        WHERE INSTR(LOWER(first_name || ' ' || last_name), l_search) > 0
           OR INSTR(LOWER(email), l_search) > 0
           OR INSTR(phone, TRIM(p_search)) > 0
        ORDER BY last_name, first_name;
END pr_search_customer;
/

CREATE OR REPLACE PROCEDURE pr_account_statement(
    p_account_id IN  accounts.account_id%TYPE,
    p_from_date  IN  DATE,
    p_to_date    IN  DATE,
    p_results    OUT SYS_REFCURSOR
) AS
BEGIN
    IF p_from_date IS NULL OR p_to_date IS NULL OR p_from_date > p_to_date THEN
        RAISE_APPLICATION_ERROR(-20021, 'Provide a valid inclusive date range.');
    END IF;

    OPEN p_results FOR
        SELECT transaction_id, transaction_type, amount, related_account_id,
               reference_id, description, created_at
        FROM transactions
        WHERE account_id = p_account_id
          AND created_at >= CAST(TRUNC(p_from_date) AS TIMESTAMP)
          AND created_at < CAST(TRUNC(p_to_date) + 1 AS TIMESTAMP)
        ORDER BY created_at, transaction_id;
END pr_account_statement;
/

CREATE OR REPLACE PROCEDURE pr_print_branch_accounts(
    p_branch_id IN branches.branch_id%TYPE
) AS
    CURSOR c_branch_accounts IS
        SELECT a.account_number, c.first_name, c.last_name, a.account_type, a.balance
        FROM accounts a
        JOIN customers c ON c.customer_id = a.customer_id
        WHERE a.branch_id = p_branch_id
        ORDER BY a.account_number;
BEGIN
    FOR l_account IN c_branch_accounts LOOP
        DBMS_OUTPUT.PUT_LINE(
            l_account.account_number || ' | ' ||
            l_account.first_name || ' ' || l_account.last_name || ' | ' ||
            l_account.account_type || ' | ' || TO_CHAR(l_account.balance, 'FM9999999990.00')
        );
    END LOOP;
END pr_print_branch_accounts;
/
