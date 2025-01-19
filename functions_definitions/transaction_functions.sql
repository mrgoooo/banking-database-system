CREATE OR REPLACE FUNCTION SummarizeTransactions(p_client_id INTEGER) RETURN VARCHAR2 IS
    v_total_spend NUMBER := 0;
    v_total_income NUMBER := 0;
    v_net_income NUMBER;
    v_transaction_count NUMBER := 0;
    v_most_used_type VARCHAR2(50);
    v_transaction_type VARCHAR2(50);
    v_transaction_amount NUMBER;
    v_max_count NUMBER := 0;

    CURSOR transaction_cursor IS
        SELECT t.amount, t.type
        FROM transactions t
        JOIN accounts a ON t.accounts_sender_account_id = a.account_id
        WHERE a.clients_client_id = p_client_id
          AND t.transaction_date >= ADD_MONTHS(SYSDATE, -1);

    TYPE type_count IS TABLE OF NUMBER INDEX BY VARCHAR2(50);
    v_type_counts type_count;

BEGIN
    OPEN transaction_cursor;
    LOOP
        FETCH transaction_cursor INTO v_transaction_amount, v_transaction_type;
        EXIT WHEN transaction_cursor%NOTFOUND;

        v_transaction_count := v_transaction_count + 1;

        IF v_transaction_amount > 0 THEN
            v_total_income := v_total_income + v_transaction_amount;
        ELSE
            v_total_spend := v_total_spend + ABS(v_transaction_amount);
        END IF;

        IF v_type_counts.EXISTS(v_transaction_type) THEN
            v_type_counts(v_transaction_type) := v_type_counts(v_transaction_type) + 1;
        ELSE
            v_type_counts(v_transaction_type) := 1;
        END IF;
    END LOOP;
    CLOSE transaction_cursor;

    v_net_income := v_total_income - v_total_spend;

    FOR i IN v_type_counts.FIRST .. v_type_counts.LAST LOOP
        IF v_type_counts(i) > v_max_count THEN
            v_max_count := v_type_counts(i);
            v_most_used_type := i;
        END IF;
    END LOOP;

    RETURN 'Total Spend: ' || v_total_spend || ', Total Income: ' || v_total_income || 
           ', Net Income: ' || v_net_income || ', Number of Transactions: ' || v_transaction_count || 
           ', Most Used Type: ' || v_most_used_type;
END;
/