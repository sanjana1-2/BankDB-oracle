CREATE OR REPLACE PACKAGE pkg_banking_errors AS
    c_invalid_account_code   CONSTANT PLS_INTEGER := -20001;
    c_invalid_amount_code    CONSTANT PLS_INTEGER := -20002;
    c_inactive_account_code  CONSTANT PLS_INTEGER := -20003;
    c_insufficient_funds_code CONSTANT PLS_INTEGER := -20004;
    c_same_account_code      CONSTANT PLS_INTEGER := -20005;
    c_immutable_ledger_code  CONSTANT PLS_INTEGER := -20090;

    e_invalid_account EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_invalid_account, -20001);
    e_invalid_amount EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_invalid_amount, -20002);
    e_inactive_account EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_inactive_account, -20003);
    e_insufficient_funds EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_insufficient_funds, -20004);
    e_same_account EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_same_account, -20005);
    e_immutable_ledger EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_immutable_ledger, -20090);
END pkg_banking_errors;
/
