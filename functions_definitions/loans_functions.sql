CREATE OR REPLACE PROCEDURE AddInterestIfPaymentDelayed(p_loan_id INTEGER) IS
    v_loan_amount NUMBER;
    v_interest_rate NUMBER := 50; -- 50 per day
    v_start_date DATE;
    v_due_date DATE;
    v_current_date DATE := SYSDATE;
    v_payment_count INTEGER;
    v_days_late INTEGER;
BEGIN
    -- Get the loan details
    SELECT amount, start_date
    INTO v_loan_amount, v_start_date
    FROM loans
    WHERE loan_id = p_loan_id;

    -- Calculate the number of payments made
    SELECT COUNT(*)
    INTO v_payment_count
    FROM transactions
    WHERE loans_loan_id = p_loan_id
      AND transaction_type = 'loan payment';

    -- Calculate the due date based on the number of payments
    v_due_date := ADD_MONTHS(v_start_date, v_payment_count);

    -- Check if the payment is delayed
    IF v_current_date > v_due_date THEN
        -- Calculate the number of days late
        v_days_late := v_current_date - v_due_date;

        -- Calculate the new loan amount with added interest
        v_loan_amount := v_loan_amount + (v_days_late * v_interest_rate);

        -- Update the loan amount
        UPDATE loans
        SET amount = v_loan_amount
        WHERE loan_id = p_loan_id;
    END IF;
END;
/