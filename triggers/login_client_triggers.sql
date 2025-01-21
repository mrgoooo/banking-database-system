-------------
--- LOGIN ---
-------------

-- Checking if the username is unique before inserting a new login
CREATE OR REPLACE TRIGGER BeforeInsertLogin
BEFORE INSERT ON logins
FOR EACH ROW
DECLARE
    v_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM logins WHERE username = :NEW.username;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Username must be unique.');
    END IF;
END;
/


CREATE SEQUENCE login_history_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE;
-- Adding a new record to the login_history table after inserting or updating a record in the logins table
CREATE OR REPLACE TRIGGER AfterInsertOrUpdateLogin
AFTER INSERT OR UPDATE ON logins
FOR EACH ROW
BEGIN
    INSERT INTO login_history (login_history_id, timestamp, ip_address, status, logins_login_id)
    VALUES (login_history_seq.NEXTVAL, SYSDATE, '127.0.0.1', 'login data change', :NEW.login_id);
END;
/

-- Preventing direct updates to the password_hash column in the logins table
CREATE OR REPLACE TRIGGER PreventDirectPasswordUpdate
BEFORE UPDATE OF password_hash ON logins
FOR EACH ROW
BEGIN
    IF NOT PasswordResetControl.g_allow_password_change THEN
        RAISE_APPLICATION_ERROR(-20006, 'Direct updates to the password are not allowed. Use the provided procedure.');
    END IF;
END;
/

---------------
--- CLIENTS ---
---------------

-- Checking if the PESEL number is unique before inserting a new client
CREATE OR REPLACE TRIGGER BeforeInsertClient
BEFORE INSERT ON clients
FOR EACH ROW
DECLARE
    v_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM clients WHERE pesel = :NEW.pesel;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'PESEL number must be unique.');
    END IF;
END;
/


-- Checking if the phone number and email address are in the correct format
CREATE OR REPLACE TRIGGER BeforeInsertOrUpdateClientPhone
BEFORE INSERT OR UPDATE ON clients
FOR EACH ROW
BEGIN
    IF NOT REGEXP_LIKE(:NEW.phone, '^\d{9}$') THEN
        RAISE_APPLICATION_ERROR(-20003, 'Phone number must be in the format XXXXXXXXX.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER BeforeInsertOrUpdateClientEmail
BEFORE INSERT OR UPDATE ON clients
FOR EACH ROW
BEGIN
    IF NOT REGEXP_LIKE(:NEW.email, '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$') THEN
        RAISE_APPLICATION_ERROR(-20003, 'Invalid email address.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER BeforeInsertOrUpdateClientPesel
BEFORE INSERT OR UPDATE ON clients
FOR EACH ROW
BEGIN
    IF NOT CheckPeselChecksum(:NEW.pesel) THEN
        RAISE_APPLICATION_ERROR(-20003, 'Invalid PESEL number.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER BeforeInsertOrUpdateClientAge
BEFORE INSERT OR UPDATE ON clients
FOR EACH ROW
BEGIN
    IF NOT CHECKPESELLEGALAGE(:NEW.pesel) THEN
        RAISE_APPLICATION_ERROR(-20003, 'Client must be at least 18 years old.');
    END IF;
END;
/