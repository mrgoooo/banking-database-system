CREATE OR REPLACE FUNCTION GetTotalBalance(p_client_id INTEGER) RETURN NUMBER IS
    v_total_balance NUMBER := 0;
    v_account_balance NUMBER;
BEGIN
    SELECT SUM(balance) INTO v_total_balance
    FROM accounts
    WHERE clients_client_id = p_client_id;

    RETURN v_total_balance;
END;