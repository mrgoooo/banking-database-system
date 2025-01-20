-- Non-trivial select statements
SELECT c.client_id, c.name, c.surname, AVG(a.balance) AS avg_balance
FROM clients c
INNER JOIN accounts a ON c.client_id = a.clients_client_id
INNER JOIN transactions t ON a.account_id = t.accounts_sender_account_id
GROUP BY c.client_id, c.name, c.surname
ORDER BY avg_balance DESC
FETCH FIRST 10 ROWS ONLY;

SELECT a.city, COUNT(c.client_id) AS client_count, SUM(l.amount) AS total_loan_amount
FROM clients c
INNER JOIN adress a ON c.adress_address_id = a.address_id
LEFT JOIN loans l ON c.client_id = l.clients_client_id
GROUP BY a.city
ORDER BY client_count DESC
FETCH FIRST 5 ROWS ONLY;

SELECT e.employee_id, e.name AS employee_name, b.name AS branch_name, COUNT(c.client_id) AS client_count
FROM clients c
INNER JOIN employees e ON c.employees_employee_id = e.employee_id
INNER JOIN branches b ON e.branches_branch_id = b.branch_id
GROUP BY e.employee_id, e.name, b.name
ORDER BY client_count DESC
FETCH FIRST 10 ROWS ONLY;





-- Test case 1: Insert valid client (should succeed)
BEGIN
    INSERT INTO employees (employee_id, name, surname, branches_branch_id)
    VALUES (9900, 'Test', 'Employee 1', 1);
    
    INSERT INTO adress (address_id, street, home_number, apartment_number, city, postal_code)
    VALUES (9900, 'Test Street 1', 1, 1, 'Test City', '12345');
    
    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id)
    VALUES (9900, 'Test', 'Client', 'test1@example.com', '123456789', '12345678901', 9900, 9900);
    DBMS_OUTPUT.PUT_LINE('Test case 1: Inserted valid client.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test case 1: Unexpected error: ' || SQLERRM);
END;
/

-- Test case 2: Insert client with invalid phone number (should raise an error)
BEGIN
    INSERT INTO employees (employee_id, name, surname, branches_branch_id)
    VALUES (9902, 'Test', 'Employee 2', 1);
    
    INSERT INTO adress (address_id, street, home_number, apartment_number, city, postal_code)
    VALUES (9902, 'Test Street 2', 3, 3, 'Test City', '12345');
    
    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id)
    VALUES (9902, 'Test', 'Client', 'test3@example.com', 'invalid_phone', '12345678902', 9902, 9902);
    DBMS_OUTPUT.PUT_LINE('Test case 2: Inserted client with invalid phone number (unexpected).');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test case 2: Expected error for invalid phone number: ' || SQLERRM);
END;
/

-- Test case 3: Insert client with invalid PESEL (should raise an error)
BEGIN
    INSERT INTO employees (employee_id, name, surname, branches_branch_id)
    VALUES (9904, 'Test', 'Employee 3', 1);
    
    INSERT INTO adress (address_id, street, home_number, apartment_number, city, postal_code)
    VALUES (9904, 'Test Street 3', 5, 5, 'Test City', '12345');
    
    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id)
    VALUES (9904, 'Test', 'Client', 'test5@example.com', '123456789', 'invalid_pesel', 9904, 9904);
    DBMS_OUTPUT.PUT_LINE('Test case 3: Inserted client with invalid PESEL (unexpected).');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test case 3: Expected error for invalid PESEL: ' || SQLERRM);
END;
/

-- Clean up test data
BEGIN
    DELETE FROM clients WHERE client_id >= 9900;
    DELETE FROM employees WHERE employee_id >= 9900;
    DELETE FROM adress WHERE address_id >= 9900;
    COMMIT;
END;
/

---------------------
--- FUNCTION TEST ---
---------------------
-- Insert test data
BEGIN
    -- Insert employee
    INSERT INTO employees (employee_id, name, surname, branches_branch_id)
    VALUES (9900, 'Test', 'Employee', 1);

    -- Insert address
    INSERT INTO adress (address_id, street, home_number, apartment_number, city, postal_code)
    VALUES (9900, 'Test Street', 1, 1, 'Test City', '12345');

    -- Insert client
    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id)
    VALUES (9900, 'Test', 'Client', 'test@example.com', '123456789', '44051401359', 9900, 9900);

    -- Insert account
    INSERT INTO accounts (account_id, account_number, balance, created_at, status, clients_client_id)
    VALUES (9900, '9900990099009900', 1000.00, SYSDATE, 'open', 9900);

    -- Insert loan
    INSERT INTO loans (loan_id, amount, intrest_rate, start_date, loan_term, clients_client_id, MONTHLY_PAYMENT)
    VALUES (9900, 5000.00, 5.0, SYSDATE, SYSDATE + 365, 9900, 1000);

    -- Insert card
    INSERT INTO cards (card_id, card_number, expiration_date, accounts_account_id, cvv)
    VALUES (9900, '1234567890123456', SYSDATE + 365, 9900, 354);

    COMMIT;
END;
/

-- Test GetClientFullName function
DECLARE
    v_full_name VARCHAR2(100);
BEGIN
    v_full_name := GetClientFullName(9900);
    DBMS_OUTPUT.PUT_LINE('Full Name: ' || v_full_name); -- Expected: 'Test Client'
END;
/

-- Test GetClientAccounts function
DECLARE
    v_accounts SYS.ODCINUMBERLIST;
BEGIN
    v_accounts := GetClientAccounts(9900);
    FOR i IN 1..v_accounts.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('Account ID: ' || v_accounts(i)); -- Expected: 'Account ID: 9900'
    END LOOP;
END;
/

-- Test GetClientCards function
DECLARE
    v_cards SYS.ODCINUMBERLIST;
BEGIN
    v_cards := GetClientCards(9900);
    FOR i IN 1..v_cards.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('Card ID: ' || v_cards(i)); -- Expected: 'Card ID: 9900'
    END LOOP;
END;
/

-- Test GetClientLoans function
DECLARE
    v_loans SYS.ODCINUMBERLIST;
BEGIN
    v_loans := GetClientLoans(9900);
    FOR i IN 1..v_loans.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('Loan ID: ' || v_loans(i)); -- Expected: 'Loan ID: 9900'
    END LOOP;
END;
/

-- Test GetClientBirthDate function
DECLARE
    v_birth_date DATE;
BEGIN
    v_birth_date := GetClientBirthDate(9900);
    DBMS_OUTPUT.PUT_LINE('Birth Date: ' || TO_CHAR(v_birth_date, 'YYYY-MM-DD')); -- Expected: 'Birth Date: 1944-05-14'
END;
/

-- Test GetClientGender function
DECLARE
    v_gender VARCHAR2(7);
BEGIN
    v_gender := GetClientGender(9900);
    DBMS_OUTPUT.PUT_LINE('Gender: ' || v_gender); -- Expected: 'Gender: M' or 'Gender: F'
END;
/

-- Test CheckPeselChecksum function
DECLARE
    v_is_valid BOOLEAN;
BEGIN
    v_is_valid := CheckPeselChecksum('44051401359');
    DBMS_OUTPUT.PUT_LINE('PESEL Checksum Valid: ' || CASE WHEN v_is_valid THEN 'TRUE' ELSE 'FALSE' END); -- Expected: 'PESEL Checksum Valid: TRUE'
END;
/

-- Delete test data
BEGIN
    DELETE FROM cards WHERE card_id = 9900;
    DELETE FROM loans WHERE loan_id = 9900;
    DELETE FROM accounts WHERE account_id = 9900;
    DELETE FROM clients WHERE client_id = 9900;
    DELETE FROM adress WHERE address_id = 9900;
    DELETE FROM employees WHERE employee_id = 9900;
    COMMIT;
END;
/