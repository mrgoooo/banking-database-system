CREATE OR REPLACE TRIGGER UpdateAccountBalancesAfterTransaction
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF :NEW.transaction_type IN ('card', 'loan payment', 'withdraw') THEN
        -- Decrease the balance for card, loan payment, or withdraw transactions
        UPDATE accounts
        SET balance = balance - :NEW.amount
        WHERE account_id = :NEW.accounts_sender_account_id;
        
        -- Increase the balance for the receiver's account in internal withdraw transactions
        IF :NEW.transaction_type = 'withdraw' AND :NEW.accounts_reciever_account_id IS NOT NULL THEN
            UPDATE accounts
            SET balance = balance + :NEW.amount
            WHERE account_id = :NEW.accounts_reciever_account_id;
        END IF;
        
    ELSIF :NEW.transaction_type = 'deposit' THEN
        -- Increase the balance for deposit transactions
        UPDATE accounts
        SET balance = balance + :NEW.amount
        WHERE account_id = :NEW.accounts_sender_account_id;
        
    ELSIF :NEW.transaction_type = 'internal' THEN
        -- Decrease the balance for the sender's account in internal transactions
        UPDATE accounts
        SET balance = balance - :NEW.amount
        WHERE account_id = :NEW.accounts_sender_account_id;
        
        -- Increase the balance for the receiver's account in internal transactions
        UPDATE accounts
        SET balance = balance + :NEW.amount
        WHERE account_id = :NEW.accounts_reciever_account_id;
        
    ELSIF :NEW.transaction_type = 'external' THEN
        -- Decrease the balance for the sender's account in external transactions
        UPDATE accounts
        SET balance = balance - :NEW.amount
        WHERE account_id = :NEW.accounts_sender_account_id;
        
    END IF;
END;
/