-- Insert test data
BEGIN
    -- Insert client
    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id)
    VALUES (9900, 'Test', 'Client', 'test@example.com', '123456789', '44051401359', 1, 1);

    -- Insert login
    INSERT INTO logins (login_id, username, password_hash, clients_client_id)
    VALUES (9900, 'testuser', '$2a$04$DJXq.cElpSY5apHAIvdXgeePLKQyd8Teiwf70c2pZtB.54ze1Aer6', 9900);

    COMMIT;
END;
/

-- Test UsernameExists function
DECLARE
    v_count INTEGER;
BEGIN
    v_count := UsernameExists('testuser');
    DBMS_OUTPUT.PUT_LINE('UsernameExists: ' || v_count); -- Expected: 1
END;
/

-- Test IsPasswordHashValid function
DECLARE
    v_is_valid NUMBER;
BEGIN
    v_is_valid := IsPasswordHashValid('testuser', '$2a$04$DJXq.cElpSY5apHAIvdXgeePLKQyd8Teiwf70c2pZtB.54ze1Aer6');
    DBMS_OUTPUT.PUT_LINE('IsPasswordHashValid: ' || v_is_valid); -- Expected: 1
END;
/

-- Test UpdateUsername procedure
BEGIN
    UpdateUsername('testuser', 'newtestuser');
    DBMS_OUTPUT.PUT_LINE('UpdateUsername: Success');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('UpdateUsername: ' || SQLERRM);
END;
/

-- Test ResetPassword procedure
BEGIN
    PasswordResetControl.ResetPassword('newtestuser', '$2a$04$C3FSNVsM/lxeRLU6pnkeUu7QcKzkR/ulDNH6zjXpdarf6jB5lUfc6');
    DBMS_OUTPUT.PUT_LINE('ResetPassword: Success');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ResetPassword: ' || SQLERRM);
END;
/

-- Test ResetLockedPassword procedure
BEGIN
    -- Lock the login
    UPDATE logins SET password_hash = 'LOCKED' WHERE username = 'newtestuser';
    COMMIT;

    PasswordResetControl.ResetLockedPassword('newtestuser', '$2a$04$QvPdQ1bybmk3jrQTak9PQe0D4FpqZomg99sqe76jGAW/TFehzLCPe', 1);
    DBMS_OUTPUT.PUT_LINE('ResetLockedPassword: Success');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ResetLockedPassword: ' || SQLERRM);
END;
/

-- Clean up test data
BEGIN
    DELETE FROM logins WHERE login_id = 9900;
    DELETE FROM clients WHERE client_id = 9900;
    COMMIT;
END;
/