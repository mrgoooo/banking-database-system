CREATE OR REPLACE FUNCTION GetClientFullName(p_client_id INTEGER) RETURN VARCHAR2 IS
    v_full_name VARCHAR2(100);
BEGIN
    SELECT name || ' ' || surname INTO v_full_name FROM clients WHERE client_id = p_client_id;
    RETURN v_full_name;
END;
/

CREATE OR REPLACE FUNCTION GetClientAccounts(p_client_id INTEGER) RETURN SYS.ODCINUMBERLIST IS
    v_accounts SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST();
BEGIN
    SELECT account_id BULK COLLECT INTO v_accounts FROM accounts WHERE clients_client_id = p_client_id;
    RETURN v_accounts;
END;
/

CREATE OR REPLACE FUNCTION GetClientCards(p_client_id INTEGER) RETURN SYS.ODCINUMBERLIST IS
    v_cards SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST();
BEGIN
    SELECT card_id BULK COLLECT INTO v_cards FROM cards c
    JOIN accounts a ON c.accounts_account_id = a.account_id
    WHERE a.clients_client_id = p_client_id;
    RETURN v_cards;
END;
/

CREATE OR REPLACE FUNCTION GetClientLoans(p_client_id INTEGER) RETURN SYS.ODCINUMBERLIST IS
    v_loans SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST();
BEGIN
    SELECT loan_id BULK COLLECT INTO v_loans FROM loans WHERE clients_client_id = p_client_id;
    RETURN v_loans;
END;
/

CREATE OR REPLACE FUNCTION GetClientBirthDate(p_client_id INTEGER) RETURN DATE IS
    v_pesel VARCHAR2(11);
    v_year NUMBER;
    v_month NUMBER;
    v_day NUMBER;
    v_birth_date DATE;
BEGIN
    SELECT pesel INTO v_pesel FROM clients WHERE client_id = p_client_id;

    v_year := TO_NUMBER(SUBSTR(v_pesel, 1, 2));
    v_month := TO_NUMBER(SUBSTR(v_pesel, 3, 2));
    v_day := TO_NUMBER(SUBSTR(v_pesel, 5, 2));

    IF v_month BETWEEN 1 AND 12 THEN
        v_year := 1900 + v_year;
    ELSIF v_month BETWEEN 21 AND 32 THEN
        v_year := 2000 + v_year;
        v_month := v_month - 20;
    ELSIF v_month BETWEEN 41 AND 52 THEN
        v_year := 2100 + v_year;
        v_month := v_month - 40;
    ELSIF v_month BETWEEN 61 AND 72 THEN
        v_year := 2200 + v_year;
        v_month := v_month - 60;
    ELSIF v_month BETWEEN 81 AND 92 THEN
        v_year := 1800 + v_year;
        v_month := v_month - 80;
    END IF;

    v_birth_date := TO_DATE(v_year || '-' || v_month || '-' || v_day, 'YYYY-MM-DD');

    RETURN v_birth_date;
END;
/

CREATE OR REPLACE FUNCTION CheckPeselLegalAge(p_pesel VARCHAR2) RETURN BOOLEAN IS
    v_year NUMBER;
    v_month NUMBER;
    v_day NUMBER;
    v_birth_date DATE;
    v_age NUMBER;
BEGIN
    v_year := TO_NUMBER(SUBSTR(p_pesel, 1, 2));
    v_month := TO_NUMBER(SUBSTR(p_pesel, 3, 2));
    v_day := TO_NUMBER(SUBSTR(p_pesel, 5, 2));

    IF v_month BETWEEN 1 AND 12 THEN
        v_year := 1900 + v_year;
    ELSIF v_month BETWEEN 21 AND 32 THEN
        v_year := 2000 + v_year;
        v_month := v_month - 20;
    ELSIF v_month BETWEEN 41 AND 52 THEN
        v_year := 2100 + v_year;
        v_month := v_month - 40;
    ELSIF v_month BETWEEN 61 AND 72 THEN
        v_year := 2200 + v_year;
        v_month := v_month - 60;
    ELSIF v_month BETWEEN 81 AND 92 THEN
        v_year := 1800 + v_year;
        v_month := v_month - 80;
    END IF;

    v_birth_date := TO_DATE(v_year || '-' || v_month || '-' || v_day, 'YYYY-MM-DD');

    v_age := TRUNC(MONTHS_BETWEEN(SYSDATE, v_birth_date) / 12);

    IF v_age >= 18 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
/


CREATE OR REPLACE FUNCTION GetClientGender(p_client_id INTEGER) RETURN CHAR IS
    v_pesel VARCHAR2(11);
    v_gender VARCHAR2(7);
    v_gender_digit NUMBER;
BEGIN
    SELECT pesel INTO v_pesel FROM clients WHERE client_id = p_client_id;

    v_gender_digit := TO_NUMBER(SUBSTR(v_pesel, 10, 1));

    IF MOD(v_gender_digit, 2) = 0 THEN
        v_gender := 'Mężczyzna';
    ELSE
        v_gender := 'Kobieta';
    END IF;

    RETURN v_gender;
END;
/

CREATE OR REPLACE FUNCTION CheckPeselChecksum(p_pesel VARCHAR2) RETURN BOOLEAN IS
    v_pesel_length NUMBER;
    v_pesel_digits SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST();
    v_pesel_checksum NUMBER;
    v_checksum_digits SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST(1, 3, 7, 9, 1, 3, 7, 9, 1, 3);
    v_checksum NUMBER;
    v_sum NUMBER := 0;
BEGIN
    v_pesel_length := LENGTH(p_pesel);

    IF v_pesel_length <> 11 THEN
        RETURN FALSE;
    END IF;

    FOR i IN 1..v_pesel_length LOOP
        v_pesel_digits.EXTEND;
        v_pesel_digits(i) := TO_NUMBER(SUBSTR(p_pesel, i, 1));
    END LOOP;

    FOR i IN 1..10 LOOP
        v_sum := v_sum + v_pesel_digits(i) * v_checksum_digits(i);
    END LOOP;

    v_checksum := 10 - MOD(v_sum, 10);

    IF v_checksum = v_pesel_digits(11) THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;