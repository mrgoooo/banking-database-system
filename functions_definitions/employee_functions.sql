CREATE OR REPLACE FUNCTION GetEmployeeFullName(p_employee_id INTEGER) RETURN VARCHAR2 IS
    v_full_name VARCHAR2(100);
BEGIN
    SELECT first_name || ' ' || last_name INTO v_full_name
    FROM employees
    WHERE employee_id = p_employee_id;

    RETURN v_full_name;
END;
/

-- Function to calculate the bonus for an employee based on their clients transactions in the last month
CREATE OR REPLACE FUNCTION CalculateEmployeeBonus(p_employee_id INTEGER) RETURN NUMBER IS
    v_bonus NUMBER := 0;
    v_transaction_amount NUMBER;
    v_bonus_percentage CONSTANT NUMBER := 0.01; -- 1% bonus

    CURSOR transaction_cursor IS
        SELECT t.amount
        FROM transactions t
        JOIN accounts a ON t.accounts_sender_account_id = a.account_id
        JOIN clients c ON a.clients_client_id = c.client_id
        WHERE c.employees_employee_id = p_employee_id
          AND t.transaction_date >= ADD_MONTHS(SYSDATE, -1);

BEGIN
    OPEN transaction_cursor;
    LOOP
        FETCH transaction_cursor INTO v_transaction_amount;
        EXIT WHEN transaction_cursor%NOTFOUND;
        v_bonus := v_bonus + (v_transaction_amount * v_bonus_percentage);
    END LOOP;
    CLOSE transaction_cursor;

    RETURN v_bonus;
END;
/

-- Procedure to change an employee's branch only if they have no assigned clients
CREATE OR REPLACE PROCEDURE ChangeEmployeeBranch(p_employee_id INTEGER, p_branch_id INTEGER) IS
    v_client_count INTEGER;
BEGIN
    -- Check if the employee has assigned clients
    SELECT COUNT(*) INTO v_client_count
    FROM clients
    WHERE employees_employee_id = p_employee_id;

    IF v_client_count = 0 THEN
        -- Change the employee's branch if no clients are assigned
        UPDATE employees
        SET branches_branch_id = p_branch_id
        WHERE employee_id = p_employee_id;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Employee not found.');
        END IF;
    ELSE
        RAISE_APPLICATION_ERROR(-20002, 'Cannot change branch. Employee has assigned clients.');
    END IF;
END;
/