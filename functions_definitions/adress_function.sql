CREATE OR REPLACE FUNCTION GetFullAddress(p_address_id INTEGER) RETURN VARCHAR2 IS
    v_street VARCHAR2(20);
    v_home_number INTEGER;
    v_apartment_number INTEGER;
    v_city VARCHAR2(20);
    v_postal_code VARCHAR2(6);
    v_full_address VARCHAR2(100);
BEGIN
    SELECT street, home_number, apartment_number, city, postal_code
    INTO v_street, v_home_number, v_apartment_number, v_city, v_postal_code
    FROM adress
    WHERE address_id = p_address_id;

    IF v_apartment_number IS NOT NULL THEN
        v_full_address := v_street || ' ' || v_home_number || '/' || v_apartment_number || ', ' || v_city || ', ' || v_postal_code;
    ELSE
        v_full_address := v_street || ' ' || v_home_number || ', ' || v_city || ', ' || v_postal_code;
    END IF;

    RETURN v_full_address;
END;
/
