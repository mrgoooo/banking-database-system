CREATE OR REPLACE TRIGGER CheckTransactionConstraints
BEFORE INSERT OR UPDATE ON transactions
FOR EACH ROW
BEGIN
    IF :NEW.transaction_type = 'card' THEN
        IF :NEW.card_id IS NULL
           OR :NEW.loans_loan_id IS NOT NULL
           OR :NEW.reciever_account_number IS NOT NULL
           OR :NEW.reciever_bank_name IS NOT NULL
           OR :NEW.accounts_reciever_account_id IS NOT NULL
        THEN
            RAISE_APPLICATION_ERROR(-20010, 'Card payment requires only card_id.');
        END IF;

    ELSIF :NEW.transaction_type = 'loan payment' THEN
        IF :NEW.loans_loan_id IS NULL
           OR :NEW.card_id IS NOT NULL
           OR :NEW.reciever_account_number IS NOT NULL
           OR :NEW.reciever_bank_name IS NOT NULL
           OR :NEW.accounts_reciever_account_id IS NOT NULL
        THEN
            RAISE_APPLICATION_ERROR(-20020, 'Loan payment requires only loans_loan_id.');
        END IF;

    ELSIF :NEW.transaction_type IN ('deposit', 'withdraw') THEN
        IF :NEW.card_id IS NOT NULL
           OR :NEW.loans_loan_id IS NOT NULL
        THEN
            RAISE_APPLICATION_ERROR(-20030, 'Deposit/Withdraw must not have card_id or loans_loan_id.');
        ELSIF (:NEW.reciever_account_number IS NOT NULL AND :NEW.reciever_bank_name IS NULL)
           OR (:NEW.reciever_account_number IS NULL AND :NEW.reciever_bank_name IS NOT NULL)
           OR (:NEW.reciever_account_number IS NOT NULL AND :NEW.accounts_reciever_account_id IS NOT NULL)
           OR (:NEW.reciever_bank_name IS NOT NULL AND :NEW.accounts_reciever_account_id IS NOT NULL)
           OR (:NEW.reciever_account_number IS NULL AND :NEW.reciever_bank_name IS NULL AND :NEW.accounts_reciever_account_id IS NULL)
        THEN
            RAISE_APPLICATION_ERROR(-20040, 'Deposit/Withdraw requires exactly one of reciever_account_number with reciever_bank_name, or accounts_reciever_account_id.');
        END IF;

    ELSE
        -- Assume external or internal
        IF :NEW.accounts_reciever_account_id IS NOT NULL THEN
            -- Internal
            IF :NEW.reciever_account_number IS NOT NULL OR :NEW.reciever_bank_name IS NOT NULL
               OR :NEW.card_id IS NOT NULL OR :NEW.loans_loan_id IS NOT NULL
            THEN
                RAISE_APPLICATION_ERROR(-20050, 'Internal transfer requires only accounts_reciever_account_id.');
            END IF;
        ELSIF :NEW.reciever_account_number IS NOT NULL THEN
            -- External
            IF :NEW.reciever_bank_name IS NULL
               OR :NEW.accounts_reciever_account_id IS NOT NULL
               OR :NEW.card_id IS NOT NULL OR :NEW.loans_loan_id IS NOT NULL
            THEN
                RAISE_APPLICATION_ERROR(-20060, 'External transfer requires reciever_account_number and reciever_bank_name.');
            END IF;
        ELSE
            RAISE_APPLICATION_ERROR(-20070, 'Unknown transaction type; missing required fields.');
        END IF;
    END IF;
END;
/