-- Non-trivial select statements
SELECT b.branch_id, b.name AS branch_name, e.employee_id, e.name AS employee_name, COUNT(c.client_id) AS client_count
FROM branches b
INNER JOIN employees e ON b.branch_id = e.branches_branch_id
INNER JOIN clients c ON e.employee_id = c.employees_employee_id
GROUP BY b.branch_id, b.name, e.employee_id, e.name
ORDER BY client_count DESC;

SELECT b.branch_id, b.name AS branch_name, a.city, a.street
FROM branches b
LEFT JOIN adress a ON b.adress_address_id = a.address_id
ORDER BY b.name;

DECLARE
    v_full_name VARCHAR2(100);
BEGIN
    v_full_name := GetEmployeeFullName(1); 
    DBMS_OUTPUT.PUT_LINE('Full Name: ' || v_full_name);
END;
/

DECLARE
    v_bonus NUMBER;
BEGIN
    -- Test case 1
    v_bonus := CalculateEmployeeBonus(1); 
    DBMS_OUTPUT.PUT_LINE('Test Case 1: ' || v_bonus);

    -- Test case 2
    v_bonus := CalculateEmployeeBonus(2); 
    DBMS_OUTPUT.PUT_LINE('Test Case 2: ' || v_bonus);

    -- Test case 3
    v_bonus := CalculateEmployeeBonus(3); 
    DBMS_OUTPUT.PUT_LINE('Test Case 3: ' || v_bonus);

    -- Test case 4
    v_bonus := CalculateEmployeeBonus(4); 
    DBMS_OUTPUT.PUT_LINE('Test Case 4: ' || v_bonus);

    -- Test case 5
    v_bonus := CalculateEmployeeBonus(5); 
    DBMS_OUTPUT.PUT_LINE('Test Case 5: ' || v_bonus);
END;
/


-- Test for CalculateEmployeeBonus function
DECLARE
    v_bonus NUMBER;
    v_employee_id INTEGER := 9900;
    v_client_id INTEGER := 9900;
    v_account_id INTEGER := 9900;
    v_transaction_id INTEGER := 9900;
    v_valid_pesel VARCHAR2(11) := '44051401359'; -- Example of a valid PESEL
BEGIN
    -- Insert test data
    INSERT INTO employees (employee_id, name, surname, branches_branch_id) 
    VALUES (v_employee_id, 'Test', 'Employee', 1);

    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id) 
    VALUES (v_client_id, 'Test', 'Client', 'test.client@example.com', '123456789', v_valid_pesel, 1, v_employee_id);

    INSERT INTO accounts (account_id, account_number, balance, created_at, status, clients_client_id) 
    VALUES (v_account_id, '9900990099009900', 1000.00, SYSDATE, 'open', v_client_id);

    INSERT INTO transactions (transaction_id, transaction_type, amount, transaction_date, description, accounts_sender_account_id) 
    VALUES (v_transaction_id, 'deposit', 500.00, SYSDATE, 'Test Transaction', v_account_id);

    -- Calculate bonus
    v_bonus := CalculateEmployeeBonus(v_employee_id);
    DBMS_OUTPUT.PUT_LINE('Calculated Bonus: ' || v_bonus || ' Expceted: 5.00');
    -- Expected output: 5.00

    -- Clean up test data
    DELETE FROM transactions WHERE transaction_id = v_transaction_id;
    DELETE FROM accounts WHERE account_id = v_account_id;
    DELETE FROM clients WHERE client_id = v_client_id;
    DELETE FROM employees WHERE employee_id = v_employee_id;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
        -- Clean up test data in case of error
        DELETE FROM transactions WHERE transaction_id = v_transaction_id;
        DELETE FROM accounts WHERE account_id = v_account_id;
        DELETE FROM clients WHERE client_id = v_client_id;
        DELETE FROM employees WHERE employee_id = v_employee_id;
        COMMIT;
END;
/

-- Test for ChangeEmployeeBranch procedure
DECLARE
    v_employee_id_with_clients INTEGER := 9901;
    v_employee_id_without_clients INTEGER := 9902;
    v_client_id INTEGER := 9901;
    v_account_id INTEGER := 9901;
    v_valid_pesel VARCHAR2(11) := '44051401359'; -- Example of a valid PESEL
    v_new_branch_id INTEGER := 2;
BEGIN
    -- Insert test data for employee with clients
    INSERT INTO employees (employee_id, name, surname, branches_branch_id) 
    VALUES (v_employee_id_with_clients, 'Test', 'EmployeeWithClients', 1);

    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id) 
    VALUES (v_client_id, 'Test', 'Client', 'test.client@example.com', '123456789', v_valid_pesel, 1, v_employee_id_with_clients);

    INSERT INTO accounts (account_id, account_number, balance, created_at, status, clients_client_id) 
    VALUES (v_account_id, '9900990099009900', 1000.00, SYSDATE, 'open', v_client_id);

    -- Insert test data for employee without clients
    INSERT INTO employees (employee_id, name, surname, branches_branch_id) 
    VALUES (v_employee_id_without_clients, 'Test', 'EmployeeWithoutClients', 1);

    -- Test case 1: changing branch for employee with clients (should raise an error)
    BEGIN
        ChangeEmployeeBranch(v_employee_id_with_clients, v_new_branch_id);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error (expected) for employee with clients: ' || SQLERRM);
    END;

    -- Test case 2: changing branch for employee without clients (should succeed)
    BEGIN
        ChangeEmployeeBranch(v_employee_id_without_clients, v_new_branch_id);
        DBMS_OUTPUT.PUT_LINE('Test case 2: Branch changed successfully for employee without clients.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Test case 2: Unexpected error for employee without clients: ' || SQLERRM);
    END;

    -- Clean up test data
    DELETE FROM accounts WHERE account_id = v_account_id;
    DELETE FROM clients WHERE client_id = v_client_id;
    DELETE FROM employees WHERE employee_id IN (v_employee_id_with_clients, v_employee_id_without_clients);

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
        -- Clean up test data in case of error
        DELETE FROM accounts WHERE account_id = v_account_id;
        DELETE FROM clients WHERE client_id = v_client_id;
        DELETE FROM employees WHERE employee_id IN (v_employee_id_with_clients, v_employee_id_without_clients);
        COMMIT;
END;
/