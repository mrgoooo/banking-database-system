-- Insert test data
BEGIN
    -- Insert client
    INSERT INTO clients (client_id, name, surname, email, phone, pesel, adress_address_id, employees_employee_id)
    VALUES (9900, 'Test', 'Client', 'test@example.com', '123456789', '44051401359', 1, 1);

    -- Insert accounts
    INSERT INTO accounts (account_id, account_number, balance, created_at, status, clients_client_id)
    VALUES (9900, '9900990099009900', 1000.00, SYSDATE, 'open', 9900);
    INSERT INTO accounts (account_id, account_number, balance, created_at, status, clients_client_id)
    VALUES (9901, '9901990199019901', 2000.00, SYSDATE, 'open', 9900);

    -- Insert transactions
    INSERT INTO transactions (transaction_id, transaction_type, amount, transaction_date, description, accounts_sender_account_id, accounts_reciever_account_id)
    VALUES (9900, 'deposit', 500.00, SYSDATE - INTERVAL '1' DAY, 'Test Deposit', 9900, NULL);
    INSERT INTO transactions (transaction_id, transaction_type, amount, transaction_date, description, accounts_sender_account_id, accounts_reciever_account_id)
    VALUES (9901, 'withdraw', 200.00, SYSDATE - INTERVAL '2' DAY, 'Test Withdraw', 9900, NULL);
    INSERT INTO transactions (transaction_id, transaction_type, amount, transaction_date, description, accounts_sender_account_id, accounts_reciever_account_id)
    VALUES (9902, 'internal', 300.00, SYSDATE - INTERVAL '3' DAY, 'Test Internal Transfer', 9900, 9901);

    COMMIT;
END;
/

-- Test SummarizeTransactions function
DECLARE
    v_summary VARCHAR2(4000);
BEGIN
    v_summary := SummarizeTransactions(9900);
    DBMS_OUTPUT.PUT_LINE('Transaction Summary: ' || v_summary);
END;
/

-- Clean up test data
BEGIN
    DELETE FROM transactions WHERE transaction_id >= 9900;
    DELETE FROM accounts WHERE account_id >= 9900;
    DELETE FROM clients WHERE client_id = 9900;
    COMMIT;
END;
/