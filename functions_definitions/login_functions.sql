CREATE OR REPLACE FUNCTION IsPasswordHashValid(p_username VARCHAR2, p_password_hash VARCHAR2) RETURN BOOLEAN IS
    v_stored_hash VARCHAR2(100);
    v_is_valid BOOLEAN := FALSE;
BEGIN
    BEGIN
        SELECT password_hash INTO v_stored_hash FROM logins WHERE username = p_username;
        IF v_stored_hash = p_password_hash THEN
            v_is_valid := TRUE;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_is_valid := FALSE;
    END;
    RETURN v_is_valid;
END;
/