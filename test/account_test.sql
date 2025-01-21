-- Insert test data
BEGIN
    -- Insert address
    INSERT INTO adress (address_id, street, home_number, apartment_number, city, postal_code)
    VALUES (9900, 'Test Street', 1, 1, 'Test City', '12345');

    -- Insert employee
    INSERT INTO employees (employee_id, name, surname, branches_branch_id)
    VALUES (9900, 'Test', 'Employee', 1);

    -- Insert client
    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id)
    VALUES (9900, 'Test', 'Client', 'test@example.com', '123456789', '44051401359', 9900, 9900);

    -- Insert accounts
    INSERT INTO accounts (account_id, account_number, balance, created_at, status, clients_client_id)
    VALUES (9900, '9900990099009900', 1000.00, SYSDATE, 'open', 9900);
    INSERT INTO accounts (account_id, account_number, balance, created_at, status, clients_client_id)
    VALUES (9901, '9901990199019901', 2000.00, SYSDATE, 'open', 9900);

    COMMIT;
END;
/

-- Test GetTotalBalance function
DECLARE
    v_total_balance NUMBER;
BEGIN
    v_total_balance := GetTotalBalance(9900);
    DBMS_OUTPUT.PUT_LINE('Total Balance: ' || v_total_balance); -- Expected: 3000.00
END;
/

-- Clean up test data
BEGIN
    DELETE FROM accounts WHERE account_id >= 9900;
    DELETE FROM clients WHERE client_id = 9900;
    DELETE FROM adress WHERE address_id = 9900;
    DELETE FROM employees WHERE employee_id = 9900;
    COMMIT;
END;
/