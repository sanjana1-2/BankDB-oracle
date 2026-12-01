CREATE OR REPLACE FUNCTION fn_account_balance(
    p_account_id IN accounts.account_id%TYPE
) RETURN NUMBER
IS
    l_balance accounts.balance%TYPE;
BEGIN
    SELECT balance
    INTO l_balance
    FROM accounts
    WHERE account_id = p_account_id;

    RETURN l_balance;
END fn_account_balance;
/

CREATE OR REPLACE FUNCTION fn_customer_total_deposits(
    p_customer_id IN customers.customer_id%TYPE
) RETURN NUMBER
IS
    l_total NUMBER(19,2);
BEGIN
    SELECT NVL(SUM(t.amount), 0)
    INTO l_total
    FROM accounts a
    JOIN transactions t ON t.account_id = a.account_id
    WHERE a.customer_id = p_customer_id
      AND t.transaction_type = 'DEPOSIT';

    RETURN l_total;
END fn_customer_total_deposits;
/
