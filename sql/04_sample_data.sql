-- Fictional demo data only. Run after the PL/SQL package has been installed.
SET DEFINE OFF

INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (1, 'BR001', 'Northstar Branch', 'Seattle', '100 Fictional Way', '555-0101');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (2, 'BR002', 'Cedar Branch', 'Portland', '200 Fictional Way', '555-0102');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (3, 'BR003', 'Summit Branch', 'Denver', '300 Fictional Way', '555-0103');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (4, 'BR004', 'Lakeside Branch', 'Chicago', '400 Fictional Way', '555-0104');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (5, 'BR005', 'Harbor Branch', 'Boston', '500 Fictional Way', '555-0105');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (6, 'BR006', 'Redwood Branch', 'San Francisco', '600 Fictional Way', '555-0106');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (7, 'BR007', 'Desert Branch', 'Phoenix', '700 Fictional Way', '555-0107');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (8, 'BR008', 'Capital Branch', 'Austin', '800 Fictional Way', '555-0108');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (9, 'BR009', 'River Branch', 'Nashville', '900 Fictional Way', '555-0109');
INSERT INTO branches (branch_id, branch_code, branch_name, city, address, phone)
VALUES (10, 'BR010', 'Maple Branch', 'Minneapolis', '1000 Fictional Way', '555-0110');

DECLARE
    TYPE t_names IS TABLE OF VARCHAR2(30) INDEX BY PLS_INTEGER;
    l_first_names t_names;
    l_last_names  t_names;
    l_name_index  PLS_INTEGER;
    l_principal   NUMBER(19,2);
    l_remaining   NUMBER(19,2);
    l_loan_status VARCHAR2(12);
BEGIN
    l_first_names(1) := 'Avery';
    l_first_names(2) := 'Jordan';
    l_first_names(3) := 'Morgan';
    l_first_names(4) := 'Riley';
    l_first_names(5) := 'Casey';
    l_first_names(6) := 'Taylor';
    l_first_names(7) := 'Quinn';
    l_first_names(8) := 'Jamie';
    l_first_names(9) := 'Cameron';
    l_first_names(10) := 'Drew';
    l_last_names(1) := 'Parker';
    l_last_names(2) := 'Reed';
    l_last_names(3) := 'Hayes';
    l_last_names(4) := 'Brooks';
    l_last_names(5) := 'Morgan';
    l_last_names(6) := 'Bennett';
    l_last_names(7) := 'Foster';
    l_last_names(8) := 'Rivera';
    l_last_names(9) := 'Coleman';
    l_last_names(10) := 'Bailey';

    FOR i IN 1..20 LOOP
        INSERT INTO employees (
            employee_id, branch_id, first_name, last_name, email, job_title,
            hire_date, salary, status
        ) VALUES (
            i, MOD(i - 1, 10) + 1, 'Employee' || TO_CHAR(i),
            'Advisor' || TO_CHAR(i), 'employee' || TO_CHAR(i) || '@example.test',
            CASE WHEN MOD(i, 3) = 0 THEN 'Loan Officer' ELSE 'Banking Associate' END,
            DATE '2018-01-01' + (i * 43), 52000 + (i * 750), 'ACTIVE'
        );
    END LOOP;

    FOR i IN 1..50 LOOP
        l_name_index := MOD(i - 1, 10) + 1;
        INSERT INTO customers (
            customer_id, first_name, last_name, email, phone,
            date_of_birth, address
        ) VALUES (
            i, l_first_names(l_name_index), l_last_names(MOD(i * 3 - 1, 10) + 1),
            'customer' || TO_CHAR(i) || '@example.test',
            '555-02' || LPAD(TO_CHAR(i), 4, '0'),
            DATE '1960-01-01' + MOD(i * 113, 18000),
            TO_CHAR(100 + i) || ' Example Avenue, Sample City'
        );
    END LOOP;

    FOR i IN 1..15 LOOP
        l_principal := 5000 + (i * 1200);
        l_loan_status := CASE
            WHEN MOD(i, 4) = 0 THEN 'PAID'
            WHEN MOD(i, 3) = 0 THEN 'PENDING'
            ELSE 'ACTIVE'
        END;
        l_remaining := CASE
            WHEN l_loan_status = 'PAID' THEN 0
            ELSE GREATEST(0, l_principal - (i * 350))
        END;
        INSERT INTO loans (
            loan_id, customer_id, branch_id, employee_id, loan_type,
            principal_amount, remaining_balance, interest_rate, status,
            opened_at, due_date
        ) VALUES (
            i, MOD(i - 1, 50) + 1, MOD(i - 1, 10) + 1, MOD(i - 1, 20) + 1,
            CASE MOD(i - 1, 4)
                WHEN 0 THEN 'PERSONAL'
                WHEN 1 THEN 'HOME'
                WHEN 2 THEN 'AUTO'
                ELSE 'BUSINESS'
            END,
            l_principal, l_remaining, 4.25 + MOD(i, 6),
            l_loan_status, DATE '2022-01-01' + (i * 23),
            DATE '2022-01-01' + (i * 23) + 365
        );
    END LOOP;

    FOR i IN 1..60 LOOP
        DECLARE
            l_opening_amount NUMBER(19,2) := 1500 + (i * 125);
            l_withdrawal     NUMBER(19,2) := 150 + (i * 5);
        BEGIN
            INSERT INTO accounts (
                account_id, customer_id, branch_id, account_number,
                account_type, balance, status, opened_at
            ) VALUES (
                i, MOD(i - 1, 50) + 1, MOD(i - 1, 10) + 1,
                seq_account_number.NEXTVAL,
                CASE MOD(i - 1, 3)
                    WHEN 0 THEN 'CHECKING'
                    WHEN 1 THEN 'SAVINGS'
                    ELSE 'BUSINESS'
                END,
                l_opening_amount - l_withdrawal, 'ACTIVE',
                SYSTIMESTAMP - NUMTODSINTERVAL(i, 'DAY')
            );

            INSERT INTO transactions (
                transaction_id, account_id, transaction_type, amount,
                description, created_at
            ) VALUES (
                seq_transaction_id.NEXTVAL, i, 'DEPOSIT', l_opening_amount,
                'Sample opening deposit',
                SYSTIMESTAMP - NUMTODSINTERVAL(MOD(i * 7, 720), 'DAY')
            );
            INSERT INTO transactions (
                transaction_id, account_id, transaction_type, amount,
                description, created_at
            ) VALUES (
                seq_transaction_id.NEXTVAL, i, 'WITHDRAWAL', l_withdrawal,
                'Sample cash withdrawal',
                SYSTIMESTAMP - NUMTODSINTERVAL(MOD(i * 11, 360), 'DAY')
            );
        END;
    END LOOP;

    FOR i IN 1..10 LOOP
        DECLARE
            l_transfer_amount NUMBER(19,2) := 50 + (i * 10);
            l_reference       NUMBER(12) := seq_transfer_ref.NEXTVAL;
        BEGIN
            UPDATE accounts
            SET balance = balance - l_transfer_amount
            WHERE account_id = i;
            UPDATE accounts
            SET balance = balance + l_transfer_amount
            WHERE account_id = i + 10;

            INSERT INTO transactions (
                transaction_id, account_id, related_account_id,
                transaction_type, amount, reference_id, description, created_at
            ) VALUES (
                seq_transaction_id.NEXTVAL, i, i + 10, 'TRANSFER_OUT',
                l_transfer_amount, l_reference, 'Sample account transfer',
                SYSTIMESTAMP - NUMTODSINTERVAL(i * 3, 'DAY')
            );
            INSERT INTO transactions (
                transaction_id, account_id, related_account_id,
                transaction_type, amount, reference_id, description, created_at
            ) VALUES (
                seq_transaction_id.NEXTVAL, i + 10, i, 'TRANSFER_IN',
                l_transfer_amount, l_reference, 'Sample account transfer',
                SYSTIMESTAMP - NUMTODSINTERVAL(i * 3, 'DAY')
            );
        END;
    END LOOP;
END;
/

COMMIT;
