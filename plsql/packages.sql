CREATE OR REPLACE PACKAGE pkg_banking AS
    PROCEDURE register_customer(
        p_first_name    IN customers.first_name%TYPE,
        p_last_name     IN customers.last_name%TYPE,
        p_email         IN customers.email%TYPE,
        p_phone         IN customers.phone%TYPE,
        p_address       IN customers.address%TYPE,
        p_date_of_birth IN customers.date_of_birth%TYPE,
        p_customer_id   OUT customers.customer_id%TYPE
    );

    PROCEDURE open_account(
        p_customer_id   IN accounts.customer_id%TYPE,
        p_branch_id     IN accounts.branch_id%TYPE,
        p_account_type  IN accounts.account_type%TYPE,
        p_account_id    OUT accounts.account_id%TYPE,
        p_account_number OUT accounts.account_number%TYPE
    );

    PROCEDURE deposit(
        p_account_id IN accounts.account_id%TYPE,
        p_amount     IN NUMBER,
        p_description IN transactions.description%TYPE DEFAULT NULL
    );

    PROCEDURE withdraw(
        p_account_id IN accounts.account_id%TYPE,
        p_amount     IN NUMBER,
        p_description IN transactions.description%TYPE DEFAULT NULL
    );

    PROCEDURE transfer(
        p_from_account_id IN accounts.account_id%TYPE,
        p_to_account_id   IN accounts.account_id%TYPE,
        p_amount          IN NUMBER,
        p_description     IN transactions.description%TYPE DEFAULT NULL
    );
END pkg_banking;
/

CREATE OR REPLACE PACKAGE BODY pkg_banking AS
    PROCEDURE validate_amount(p_amount IN NUMBER) IS
    BEGIN
        IF p_amount IS NULL OR p_amount <= 0 OR p_amount <> ROUND(p_amount, 2) THEN
            RAISE_APPLICATION_ERROR(
                pkg_banking_errors.c_invalid_amount_code,
                'Amount must be greater than zero and have no more than two decimal places.'
            );
        END IF;
    END validate_amount;

    PROCEDURE register_customer(
        p_first_name    IN customers.first_name%TYPE,
        p_last_name     IN customers.last_name%TYPE,
        p_email         IN customers.email%TYPE,
        p_phone         IN customers.phone%TYPE,
        p_address       IN customers.address%TYPE,
        p_date_of_birth IN customers.date_of_birth%TYPE,
        p_customer_id   OUT customers.customer_id%TYPE
    ) IS
    BEGIN
        p_customer_id := seq_customer_id.NEXTVAL;
        INSERT INTO customers (
            customer_id, first_name, last_name, email, phone, address, date_of_birth
        ) VALUES (
            p_customer_id, TRIM(p_first_name), TRIM(p_last_name),
            LOWER(TRIM(p_email)), TRIM(p_phone), TRIM(p_address), p_date_of_birth
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END register_customer;

    PROCEDURE open_account(
        p_customer_id   IN accounts.customer_id%TYPE,
        p_branch_id     IN accounts.branch_id%TYPE,
        p_account_type  IN accounts.account_type%TYPE,
        p_account_id    OUT accounts.account_id%TYPE,
        p_account_number OUT accounts.account_number%TYPE
    ) IS
    BEGIN
        p_account_id := seq_account_id.NEXTVAL;
        p_account_number := seq_account_number.NEXTVAL;
        INSERT INTO accounts (
            account_id, customer_id, branch_id, account_number,
            account_type, balance, status
        ) VALUES (
            p_account_id, p_customer_id, p_branch_id, p_account_number,
            UPPER(TRIM(p_account_type)), 0, 'ACTIVE'
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END open_account;

    PROCEDURE deposit(
        p_account_id IN accounts.account_id%TYPE,
        p_amount     IN NUMBER,
        p_description IN transactions.description%TYPE DEFAULT NULL
    ) IS
        l_status accounts.status%TYPE;
    BEGIN
        validate_amount(p_amount);
        BEGIN
            SELECT status
            INTO l_status
            FROM accounts
            WHERE account_id = p_account_id
            FOR UPDATE;

            IF l_status <> 'ACTIVE' THEN
                RAISE_APPLICATION_ERROR(
                    pkg_banking_errors.c_inactive_account_code,
                    'Deposits require an active account.'
                );
            END IF;

            UPDATE accounts
            SET balance = balance + p_amount
            WHERE account_id = p_account_id;

            INSERT INTO transactions (
                transaction_id, account_id, transaction_type, amount, description
            ) VALUES (
                seq_transaction_id.NEXTVAL, p_account_id, 'DEPOSIT', p_amount, p_description
            );
            COMMIT;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                ROLLBACK;
                RAISE_APPLICATION_ERROR(
                    pkg_banking_errors.c_invalid_account_code, 'Account does not exist.'
                );
            WHEN OTHERS THEN
                ROLLBACK;
                RAISE;
        END;
    END deposit;

    PROCEDURE withdraw(
        p_account_id IN accounts.account_id%TYPE,
        p_amount     IN NUMBER,
        p_description IN transactions.description%TYPE DEFAULT NULL
    ) IS
        l_balance accounts.balance%TYPE;
        l_status  accounts.status%TYPE;
    BEGIN
        validate_amount(p_amount);
        BEGIN
            SELECT balance, status
            INTO l_balance, l_status
            FROM accounts
            WHERE account_id = p_account_id
            FOR UPDATE;

            IF l_status <> 'ACTIVE' THEN
                RAISE_APPLICATION_ERROR(
                    pkg_banking_errors.c_inactive_account_code,
                    'Withdrawals require an active account.'
                );
            END IF;
            IF l_balance < p_amount THEN
                RAISE_APPLICATION_ERROR(
                    pkg_banking_errors.c_insufficient_funds_code,
                    'Insufficient funds for this withdrawal.'
                );
            END IF;

            UPDATE accounts
            SET balance = balance - p_amount
            WHERE account_id = p_account_id;

            INSERT INTO transactions (
                transaction_id, account_id, transaction_type, amount, description
            ) VALUES (
                seq_transaction_id.NEXTVAL, p_account_id, 'WITHDRAWAL', p_amount, p_description
            );
            COMMIT;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                ROLLBACK;
                RAISE_APPLICATION_ERROR(
                    pkg_banking_errors.c_invalid_account_code, 'Account does not exist.'
                );
            WHEN OTHERS THEN
                ROLLBACK;
                RAISE;
        END;
    END withdraw;

    PROCEDURE transfer(
        p_from_account_id IN accounts.account_id%TYPE,
        p_to_account_id   IN accounts.account_id%TYPE,
        p_amount          IN NUMBER,
        p_description     IN transactions.description%TYPE DEFAULT NULL
    ) IS
        l_from_balance accounts.balance%TYPE;
        l_to_balance   accounts.balance%TYPE;
        l_from_status  accounts.status%TYPE;
        l_to_status    accounts.status%TYPE;
        l_reference_id transactions.reference_id%TYPE;
    BEGIN
        validate_amount(p_amount);
        IF p_from_account_id IS NULL OR p_to_account_id IS NULL THEN
            RAISE_APPLICATION_ERROR(
                pkg_banking_errors.c_invalid_account_code, 'Both account IDs are required.'
            );
        END IF;
        IF p_from_account_id = p_to_account_id THEN
            RAISE_APPLICATION_ERROR(
                pkg_banking_errors.c_same_account_code, 'Source and destination must differ.'
            );
        END IF;

        BEGIN
            -- Lock in account-ID order so opposite-direction transfers use the same lock order.
            IF p_from_account_id < p_to_account_id THEN
                SELECT balance, status INTO l_from_balance, l_from_status
                FROM accounts WHERE account_id = p_from_account_id FOR UPDATE;
                SELECT balance, status INTO l_to_balance, l_to_status
                FROM accounts WHERE account_id = p_to_account_id FOR UPDATE;
            ELSE
                SELECT balance, status INTO l_to_balance, l_to_status
                FROM accounts WHERE account_id = p_to_account_id FOR UPDATE;
                SELECT balance, status INTO l_from_balance, l_from_status
                FROM accounts WHERE account_id = p_from_account_id FOR UPDATE;
            END IF;

            IF l_from_status <> 'ACTIVE' OR l_to_status <> 'ACTIVE' THEN
                RAISE_APPLICATION_ERROR(
                    pkg_banking_errors.c_inactive_account_code,
                    'Transfers require two active accounts.'
                );
            END IF;
            IF l_from_balance < p_amount THEN
                RAISE_APPLICATION_ERROR(
                    pkg_banking_errors.c_insufficient_funds_code,
                    'Insufficient funds for this transfer.'
                );
            END IF;

            UPDATE accounts
            SET balance = balance - p_amount
            WHERE account_id = p_from_account_id;
            UPDATE accounts
            SET balance = balance + p_amount
            WHERE account_id = p_to_account_id;

            l_reference_id := seq_transfer_ref.NEXTVAL;
            INSERT INTO transactions (
                transaction_id, account_id, related_account_id, transaction_type,
                amount, reference_id, description
            ) VALUES (
                seq_transaction_id.NEXTVAL, p_from_account_id, p_to_account_id,
                'TRANSFER_OUT', p_amount, l_reference_id, p_description
            );
            INSERT INTO transactions (
                transaction_id, account_id, related_account_id, transaction_type,
                amount, reference_id, description
            ) VALUES (
                seq_transaction_id.NEXTVAL, p_to_account_id, p_from_account_id,
                'TRANSFER_IN', p_amount, l_reference_id, p_description
            );
            COMMIT;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                ROLLBACK;
                RAISE_APPLICATION_ERROR(
                    pkg_banking_errors.c_invalid_account_code,
                    'Source or destination account does not exist.'
                );
            WHEN OTHERS THEN
                ROLLBACK;
                RAISE;
        END;
    END transfer;
END pkg_banking;
/
