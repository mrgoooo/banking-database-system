SELECT a.city, COUNT(c.client_id) AS client_count
FROM Adress a
INNER JOIN clients c ON a.address_id = c.adress_address_id
WHERE a.city LIKE 'W%'
GROUP BY a.city
HAVING COUNT(c.client_id) > 5;

SELECT city, COUNT(DISTINCT postal_code) AS unique_postal_codes
FROM Adress
WHERE city = 'Warszawa'
GROUP BY city;

SELECT a.address_id, a.street, a.city, c.name, c.surname
FROM Adress a
INNER JOIN clients c ON a.address_id = c.adress_address_id
WHERE a.postal_code LIKE '50-%'
ORDER BY c.surname;

-- Złącza tabele, grupuje według miasta, filtruje miasta z >5 klientami, sortuje według średniego salda i zwraca 5 wierszy.
SELECT a.city, COUNT(c.client_id) AS client_count, AVG(ac.balance) AS avg_balance, MAX(l.amount) AS max_loan
FROM Adress a
INNER JOIN clients c ON a.address_id = c.adress_address_id
INNER JOIN accounts ac ON c.client_id = ac.clients_client_id
INNER JOIN loans l ON c.client_id = l.clients_client_id
GROUP BY a.city
HAVING COUNT(c.client_id) > 2
ORDER BY avg_balance DESC
FETCH FIRST 5 ROWS ONLY;

// Complex test for GetFullAddress function
DECLARE
    v_full_address VARCHAR2(255);
BEGIN
    -- Test case 1: Valid address ID
    v_full_address := GetFullAddress(1);
    DBMS_OUTPUT.PUT_LINE('Test Case 1: ' || v_full_address);

    -- Test case 2: Address ID with special characters
    v_full_address := GetFullAddress(2);
    DBMS_OUTPUT.PUT_LINE('Test Case 3: ' || v_full_address);

    -- Test case 3: Address ID with NULL values in some fields
    v_full_address := GetFullAddress(3);
    DBMS_OUTPUT.PUT_LINE('Test Case 4: ' || v_full_address);

    -- Test case 54 Address ID with maximum length fields
    v_full_address := GetFullAddress(4);
    DBMS_OUTPUT.PUT_LINE('Test Case 5: ' || v_full_address);

    -- Test case 5: Non-existent address ID
    v_full_address := GetFullAddress(9999);
    DBMS_OUTPUT.PUT_LINE('Test Case 2: ' || v_full_address);
    -- Expected output:  error message
END;
/

