CREATE OR REPLACE TRIGGER AfterInsertFailVerification
AFTER INSERT ON login_history
FOR EACH ROW
DECLARE
    v_failed_attempts INTEGER;
BEGIN
    IF :NEW.status = 'fail' THEN
        -- Count the number of consecutive failed attempts for the user
        SELECT COUNT(*)
        INTO v_failed_attempts
        FROM login_history
        WHERE logins_login_id = :NEW.logins_login_id
          AND status = 'fail'
          AND timestamp >= (SELECT NVL(MAX(timestamp), TO_DATE('1970-01-01', 'YYYY-MM-DD'))
                            FROM login_history
                            WHERE logins_login_id = :NEW.logins_login_id
                              AND status = 'success');

        -- Lock the account if there are 3 or more consecutive failed attempts
        IF v_failed_attempts >= 3 THEN
            UPDATE logins
            SET password_hash = 'LOCKED'
            WHERE login_id = :NEW.logins_login_id;
        END IF;
    END IF;
END;
/