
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