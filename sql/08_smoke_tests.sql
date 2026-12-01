-- Run once after installing the schema and sample data. This creates committed test records.
SET SERVEROUTPUT ON

DECLARE
    l_customer_id      customers.customer_id%TYPE;
    l_from_account_id  accounts.account_id%TYPE;
    l_to_account_id    accounts.account_id%TYPE;
    l_account_number   accounts.account_number%TYPE;
    l_from_before      accounts.balance%TYPE;
    l_to_before        accounts.balance%TYPE;
    l_ledger_id        transactions.transaction_id%TYPE;
BEGIN
    pkg_banking.register_customer(
        'Test', 'Customer', 'bankdb.smoke@example.test', '555-0999',
        '999 Test Lane, Sample City', DATE '1990-01-01', l_customer_id
    );
    pkg_banking.open_account(l_customer_id, 1, 'CHECKING', l_from_account_id, l_account_number);
    pkg_banking.open_account(l_customer_id, 1, 'SAVINGS', l_to_account_id, l_account_number);

    pkg_banking.deposit(l_from_account_id, 1000, 'Smoke test deposit');
    pkg_banking.deposit(l_to_account_id, 100, 'Smoke test opening amount');
    pkg_banking.withdraw(l_from_account_id, 150, 'Smoke test withdrawal');
    pkg_banking.transfer(l_from_account_id, l_to_account_id, 250, 'Smoke test transfer');

    IF fn_account_balance(l_from_account_id) <> 600
       OR fn_account_balance(l_to_account_id) <> 350 THEN
        RAISE_APPLICATION_ERROR(-20991, 'Successful operation balance check failed.');
    END IF;

    BEGIN
        pkg_banking.deposit(l_from_account_id, 1.234, 'Expected invalid precision');
        RAISE_APPLICATION_ERROR(-20997, 'Fractional-cent deposit unexpectedly succeeded.');
    EXCEPTION
        WHEN pkg_banking_errors.e_invalid_amount THEN
            NULL;
    END;

    l_from_before := fn_account_balance(l_from_account_id);
    l_to_before := fn_account_balance(l_to_account_id);
    BEGIN
        pkg_banking.transfer(l_from_account_id, l_to_account_id, 999999, 'Expected rollback');
        RAISE_APPLICATION_ERROR(-20992, 'Insufficient-funds transfer unexpectedly succeeded.');
    EXCEPTION
        WHEN pkg_banking_errors.e_insufficient_funds THEN
            NULL;
    END;

    IF fn_account_balance(l_from_account_id) <> l_from_before
       OR fn_account_balance(l_to_account_id) <> l_to_before THEN
        RAISE_APPLICATION_ERROR(-20993, 'Failed transfer changed an account balance.');
    END IF;

    BEGIN
        pkg_banking.deposit(-999, 25, 'Expected invalid account');
        RAISE_APPLICATION_ERROR(-20994, 'Invalid-account deposit unexpectedly succeeded.');
    EXCEPTION
        WHEN pkg_banking_errors.e_invalid_account THEN
            NULL;
    END;

    BEGIN
        UPDATE accounts SET balance = -1 WHERE account_id = l_from_account_id;
        RAISE_APPLICATION_ERROR(-20995, 'Negative balance unexpectedly passed its constraint.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -2290 THEN
                RAISE;
            END IF;
    END;

    SELECT MIN(transaction_id)
    INTO l_ledger_id
    FROM transactions
    WHERE account_id = l_from_account_id;
    BEGIN
        UPDATE transactions
        SET description = 'Attempted ledger edit'
        WHERE transaction_id = l_ledger_id;
        RAISE_APPLICATION_ERROR(-20996, 'Ledger update unexpectedly succeeded.');
    EXCEPTION
        WHEN pkg_banking_errors.e_immutable_ledger THEN
            NULL;
    END;

    DBMS_OUTPUT.PUT_LINE('BankDB smoke tests passed. Test records were committed.');
END;
/
