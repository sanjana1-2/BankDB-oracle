CREATE OR REPLACE TRIGGER trg_accounts_updated_at
BEFORE UPDATE ON accounts
FOR EACH ROW
BEGIN
    :NEW.updated_at := SYSTIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER trg_transactions_immutable
BEFORE UPDATE OR DELETE ON transactions
FOR EACH ROW
BEGIN
    RAISE_APPLICATION_ERROR(
        pkg_banking_errors.c_immutable_ledger_code,
        'Transaction ledger rows cannot be changed or deleted.'
    );
END;
/
