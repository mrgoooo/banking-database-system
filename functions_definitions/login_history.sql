CREATE OR REPLACE FUNCTION HowLongFromLastLogin(p_login_id INTEGER) RETURN NUMBER IS
    v_last_login_date TIMESTAMP;
    v_minutes_since_last_login NUMBER;
BEGIN
    SELECT MAX(timestamp) INTO v_last_login_date
    FROM login_history
    WHERE logins_login_id = p_login_id;

    IF v_last_login_date IS NULL THEN
        RETURN NULL;
    ELSE
        v_minutes_since_last_login := EXTRACT(MINUTE FROM (SYSTIMESTAMP - v_last_login_date)) +
                                      EXTRACT(HOUR FROM (SYSTIMESTAMP - v_last_login_date)) * 60 +
                                      EXTRACT(DAY FROM (SYSTIMESTAMP - v_last_login_date)) * 24 * 60;
        RETURN v_minutes_since_last_login;
    END IF;
END;
/

