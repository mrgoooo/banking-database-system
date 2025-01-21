-- Insert test data
BEGIN
    -- Insert client
    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id)
    VALUES (9900, 'Test', 'Client', 'test@example.com', '123456789', '44051401359', 1, 1);

    -- Insert login
    INSERT INTO logins (login_id, username, password_hash, clients_client_id)
    VALUES (9900, 'testuser', '$2a$04$DJXq.cElpSY5apHAIvdXgeePLKQyd8Teiwf70c2pZtB.54ze1Aer6', 9900);

    -- Insert login history
    INSERT INTO login_history (login_history_id, timestamp, ip_address, status, logins_login_id)
    VALUES (9900, SYSTIMESTAMP - INTERVAL '1' DAY, '127.0.0.1', 'success', 9900);
    INSERT INTO login_history (login_history_id, timestamp, ip_address, status, logins_login_id)
    VALUES (9901, SYSTIMESTAMP - INTERVAL '2' DAY, '127.0.0.1', 'fail', 9900);

    COMMIT;
END;
/

-- Test HowLongFromLastLogin function
DECLARE
    v_minutes_since_last_login NUMBER;
BEGIN
    v_minutes_since_last_login := HowLongFromLastLogin(9900);
    DBMS_OUTPUT.PUT_LINE('Minutes Since Last Login: ' || v_minutes_since_last_login); -- Expected: 1440 (1 day)
END;
/

-- Clean up test data
BEGIN
    DELETE FROM login_history WHERE login_history_id >= 9900;
    DELETE FROM logins WHERE login_id = 9900;
    DELETE FROM clients WHERE client_id = 9900;
    COMMIT;
END;
/