CREATE OR REPLACE TRIGGER UpdateAccountBalanceAfterTransaction
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF :NEW.transaction_type IN ('card', 'loan payment', 'withdraw') THEN
        -- Decrease the balance for card, loan payment, or withdraw transactions
        UPDATE accounts
        SET balance = balance - :NEW.amount
        WHERE account_id = :NEW.accounts_sender_account_id;
    ELSIF :NEW.transaction_type = 'deposit' THEN
        -- Increase the balance for deposit transactions
        UPDATE accounts
        SET balance = balance + :NEW.amount
        WHERE account_id = :NEW.accounts_sender_account_id;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER UpdateReceiverAccountBalanceAfterInternalWithdraw
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF :NEW.transaction_type = 'withdraw' AND :NEW.accounts_reciever_account_id IS NOT NULL THEN
        -- Increase the balance for the receiver's account in internal withdraw transactions
        UPDATE accounts
        SET balance = balance + :NEW.amount
        WHERE account_id = :NEW.accounts_reciever_account_id;
    END IF;
END;
/