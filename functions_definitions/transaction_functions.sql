CREATE OR REPLACE FUNCTION SummarizeTransactions(p_client_id INTEGER) RETURN VARCHAR2 IS
    v_total_spend NUMBER := 0;
    v_total_income NUMBER := 0;
    v_net_income NUMBER;
    v_transaction_count NUMBER := 0;
    v_most_used_type VARCHAR2(50);
    v_transaction_type VARCHAR2(50);
    v_transaction_amount NUMBER;
    v_sender_account_id NUMBER;
    v_receiver_account_id NUMBER;
    v_max_count NUMBER := 0;

    CURSOR transaction_cursor IS
        SELECT t.amount, t.transaction_type, t.accounts_sender_account_id, t.accounts_reciever_account_id
        FROM transactions t
        JOIN accounts a1 ON t.accounts_sender_account_id = a1.account_id
        JOIN accounts a2 ON t.accounts_reciever_account_id = a2.account_id
        WHERE (a1.clients_client_id = p_client_id OR a2.clients_client_id = p_client_id)
          AND t.transaction_date >= ADD_MONTHS(SYSDATE, -1);

    TYPE type_count IS TABLE OF NUMBER INDEX BY VARCHAR2(50);
    v_type_counts type_count;

    v_key VARCHAR2(50);

BEGIN
    OPEN transaction_cursor;
    LOOP
        FETCH transaction_cursor INTO v_transaction_amount, v_transaction_type, v_sender_account_id, v_receiver_account_id;
        EXIT WHEN transaction_cursor%NOTFOUND;

        -- Ignore transactions where the client is both the sender and receiver
        IF v_sender_account_id = v_receiver_account_id THEN
            CONTINUE;
        END IF;

        v_transaction_count := v_transaction_count + 1;

        IF v_transaction_type = 'withdraw' OR v_transaction_type = 'internal' THEN
            IF v_receiver_account_id = p_client_id THEN
                v_total_income := v_total_income + v_transaction_amount;
            ELSE
                v_total_spend := v_total_spend + ABS(v_transaction_amount);
            END IF;
        ELSE
            IF v_sender_account_id = p_client_id THEN
                IF v_transaction_type = 'deposit' THEN
                    v_total_income := v_total_income + v_transaction_amount;
                ELSE
                    v_total_spend := v_total_spend + ABS(v_transaction_amount);
                END IF;
            END IF;
        END IF;

        IF v_type_counts.EXISTS(v_transaction_type) THEN
            v_type_counts(v_transaction_type) := v_type_counts(v_transaction_type) + 1;
        ELSE
            v_type_counts(v_transaction_type) := 1;
        END IF;
    END LOOP;
    CLOSE transaction_cursor;

    v_net_income := v_total_income - v_total_spend;

    v_key := v_type_counts.FIRST;
    WHILE v_key IS NOT NULL LOOP
        IF v_type_counts(v_key) > v_max_count THEN
            v_max_count := v_type_counts(v_key);
            v_most_used_type := v_key;
        END IF;
        v_key := v_type_counts.NEXT(v_key);
    END LOOP;

    RETURN 'Total Spend: ' || v_total_spend || ', Total Income: ' || v_total_income || 
           ', Net Income: ' || v_net_income || ', Number of Transactions: ' || v_transaction_count || 
           ', Most Used Type: ' || v_most_used_type;
END;
