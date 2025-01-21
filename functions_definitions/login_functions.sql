CREATE OR REPLACE FUNCTION UsernameExists(p_username VARCHAR2) RETURN NUMBER IS
    v_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM logins WHERE username = p_username;
    RETURN v_count;
END;
/

CREATE OR REPLACE FUNCTION IsPasswordHashValid(p_username VARCHAR2, p_password_hash VARCHAR2) 
RETURN NUMBER 
IS
    v_stored_hash VARCHAR2(100);
    v_client_id NUMBER := 0;
BEGIN
    BEGIN
        SELECT password_hash, clients_client_id 
        INTO v_stored_hash, v_client_id 
        FROM logins 
        WHERE username = p_username;

        IF v_stored_hash = p_password_hash THEN
            RETURN v_client_id;
        ELSE
            v_client_id := 0;
        END IF;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
    END;
    RETURN v_client_id;
END;
/

DECLARE
    result NUMBER;
BEGIN
    result := IsPasswordHashValid('xcourtenay0', '$2a$04$c3JZC507Pgx9NdtceBs1gOsQcsLwTtoCAyGApX441Xa9h4BZ6J61i');
    DBMS_OUTPUT.PUT_LINE('Result: ' || result);
END;
/



CREATE OR REPLACE PROCEDURE UpdateUsername(p_old_username VARCHAR2, p_new_username VARCHAR2) IS
BEGIN
    -- Check if the old username exists
    IF UsernameExists(p_old_username) = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Old username not found.');
    END IF;

    -- Check if the new username already exists
    IF UsernameExists(p_new_username) > 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'New username already exists.');
    END IF;

    -- Update the username
    UPDATE logins
    SET username = p_new_username
    WHERE username = p_old_username;

    -- Check if the update was successful
    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Failed to update username.');
    END IF;
END;
/

CREATE OR REPLACE PACKAGE PasswordResetControl AS
    PROCEDURE ResetPassword(p_username VARCHAR2, p_new_password_hash VARCHAR2);
    PROCEDURE ResetLockedPassword(p_username VARCHAR2, p_new_password_hash VARCHAR2, p_employee_id INTEGER);
    PROCEDURE AllowPasswordChange;
    PROCEDURE DisallowPasswordChange;
    g_allow_password_change BOOLEAN := FALSE;
END PasswordResetControl;
/

CREATE OR REPLACE PACKAGE BODY PasswordResetControl AS

    PROCEDURE AllowPasswordChange IS
    BEGIN
        g_allow_password_change := TRUE;
    END AllowPasswordChange;

    PROCEDURE DisallowPasswordChange IS
    BEGIN
        g_allow_password_change := FALSE;
    END DisallowPasswordChange;

    PROCEDURE ResetPassword(p_username VARCHAR2, p_new_password_hash VARCHAR2) IS
        v_current_password_hash VARCHAR2(100);
        v_user_count INTEGER;
    BEGIN
        -- Check if the username exists
        SELECT COUNT(*) INTO v_user_count FROM logins WHERE username = p_username;
        IF v_user_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Username not found.');
        END IF;

        -- Retrieve the current password hash
        SELECT password_hash INTO v_current_password_hash FROM logins WHERE username = p_username;

        -- Check if login is locked
        IF v_current_password_hash = 'LOCKED' THEN
            RAISE_APPLICATION_ERROR(-20004, 'Password change not allowed. Login is locked.');
        END IF;

        -- Check if the new password hash is the same as the current one
        IF v_current_password_hash = p_new_password_hash THEN
            RAISE_APPLICATION_ERROR(-20003, 'The new password cannot be the same as the current password.');
        ELSE
            -- Allow password change
            AllowPasswordChange;

            -- Update the password hash
            UPDATE logins
            SET password_hash = p_new_password_hash
            WHERE username = p_username;

            -- Disallow password change
            DisallowPasswordChange;

            -- Check if the update was successful
            IF SQL%ROWCOUNT = 0 THEN
                RAISE_APPLICATION_ERROR(-20002, 'Failed to update password.');
            END IF;
        END IF;
    END ResetPassword;

    PROCEDURE ResetLockedPassword(p_username VARCHAR2, p_new_password_hash VARCHAR2, p_employee_id INTEGER) IS
        v_current_password_hash VARCHAR2(60);
        v_client_id INTEGER;
        v_assigned_employee_id INTEGER;
    BEGIN
        -- Check if the username exists, retrieve the current password hash, client ID, and assigned employee ID
        BEGIN
            SELECT l.password_hash, c.client_id, c.employees_employee_id
            INTO v_current_password_hash, v_client_id, v_assigned_employee_id
            FROM logins l
            JOIN clients c ON l.clients_client_id = c.client_id
            WHERE l.username = p_username;

            IF v_current_password_hash != 'LOCKED' THEN
                RAISE_APPLICATION_ERROR(-20003, 'Login is not locked.');
            END IF;

            IF v_assigned_employee_id != p_employee_id THEN
                RAISE_APPLICATION_ERROR(-20005, 'Employee is not assigned to this client.');
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20001, 'Username not found.');
        END;

        -- Allow password change
        AllowPasswordChange;

        -- Update the password hash
        UPDATE logins
        SET password_hash = p_new_password_hash
        WHERE username = p_username;

        -- Disallow password change
        DisallowPasswordChange;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'Failed to update password.');
        END IF;
    END ResetLockedPassword;

END PasswordResetControl;
/