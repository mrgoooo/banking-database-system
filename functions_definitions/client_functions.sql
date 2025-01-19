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

