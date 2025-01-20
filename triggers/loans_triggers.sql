CREATE OR REPLACE TRIGGER CheckAndUpdateLoanInterest
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF :NEW.transaction_type = 'loan payment' THEN
        -- Subtract the payment amount from the loan amount
        UPDATE loans
        SET amount = amount - :NEW.amount
        WHERE loan_id = :NEW.loans_loan_id;

        -- Call the procedure to add interest if the payment is delayed
        AddInterestIfPaymentDelayed(:NEW.loans_loan_id);
    END IF;
END;
/