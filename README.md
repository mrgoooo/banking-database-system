# BD1_24Z_Projekt_Z17 - Prosty Sytem Bankowy

## Cel projektu

Celem projektu było zaprojektowanie i wdrożenie prostego systemu bazodanowego, który umożliwia przechowywanie i zarządzanie danymi małego banku. System miał być funkcjonalny, wygodny w obsłudze oraz zapewniać szybki dostęp do danych. Całość została zrealizowana przy użyciu Oracle SQL/ Projekt uwzględniał podstawowe potrzeby banku, takie jak obsługa klientów, kont, transakcji, kart płatniczych oraz pożyczek.

## Struktura projektu
```
BD1_24Z_Projekt_Z17/
├─ triggers/            --> Definicje wywzalaczy wraz ze skryptem
|                            |-> pozwalającym skompilować wszystkie na raz
├─ functions/           --> Definicje funkcji wraz ze skryptem
|                            |-> pozwalającym skompilować wszystkie na raz
├─ backend_frontend/    --> Aplikacja internetowa prezentująca wykorzystanie bazy danych
├─ insert_scripts/      --> Skrypty do załadowania bazy danych
├─ images/              --> Zrzuty ekranu z aplikacji internetowej
├─ create_db.sql        --> Skrypt DDL tworzący bazę danych
├─ ER.png               --> Schemat encyjny
├─ Relational.png       --> Schemat relacyjny
├─ tests/               --> Skrypty testujące/pokazujące działanie bazy danych
```
## Analiza rozwiązania bazy danych

### Mocne strony:

- Relacyjny model danych: Struktura opiera się na dobrze zdefiniowanych relacjach między tabelami z użyciem kluczy obcych, co gwarantuje integralność danych.
- Kompleksowość: Uwzględniono kluczowe elementy systemu bankowego, takie jak konta, karty, pożyczki i transakcje.
- Bezpieczeństwo: Hasła w tabeli logins przechowywane są w formie zahaszowanej (password_hash).
- Modularność: Struktura bazy jest elastyczna i pozwala na łatwą rozbudowę o nowe funkcjonalności.

### Słabe strony:

- Brak obsługi wielowalutowości: Tabela transactions oraz accounts nie uwzględniają pola dla waluty, co ogranicza użyteczność w przypadku kont międzynarodowych.

### Możliwości ulepszeń:

- Wydzielenie tabeli dla danych adresowych w celu ich lepszej normalizacji.
- Dodanie obsługi wielowalutowości poprzez pole currency w tabelach accounts i transactions.
- Implementacja dodatkowych ograniczeń na poziomie bazy (np. unikalność email w tabeli clients).

### Wnioski:

Baza danych dobrze spełnia swoje zadanie w prostym systemie bankowym, ale można ją ulepszyć, aby lepiej radziła sobie z większą ilością danych lub z większym bankiem.


## Opis implementacji

### Schemat ER

![alt text](ER.png)

### Schemat relacyjny

![alt text](relational.png)

### Opis tabel

- **accounts** – Przechowuje informacje o kontach klientów, takie jak numer konta, saldo, data utworzenia i status konta.
- **adress** – Zawiera dane adresowe, w tym ulicę, numer domu, numer mieszkania, miasto i kod pocztowy.
- **branches** – Przechowuje informacje o oddziałach banku, takie jak nazwa, numer telefonu oraz powiązanie z adresem.
- **cards** – Rejestruje dane o kartach płatniczych, w tym numer karty, datę wygaśnięcia oraz kod CVV.
- **clients** – Zawiera dane klientów, takie jak imię, nazwisko, adres e-mail, numer telefonu i PESEL.
- **employees** – Przechowuje dane pracowników banku, w tym ich imiona, nazwiska oraz przypisanie do oddziałów.
- **loans** – Rejestruje informacje o pożyczkach, takie jak kwota, oprocentowanie, okres spłaty i miesięczna rata.
- **login_history** – Zawiera historię logowań użytkowników z informacjami o dacie, adresie IP i statusie logowania.
- **logins** – Przechowuje dane logowania klientów, w tym nazwę użytkownika i hasz hasła.
- **transactions** – Rejestruje szczegóły transakcji, takie jak typ, kwota, data, opis oraz powiązanie z kontami, kartami i pożyczkami.

### Opis relacji między tableami

- **accounts → clients** – Konto jest przypisane do jednego klienta.
- **branches → adress** – Oddział jest powiązany z jednym adresem.
- **cards → accounts** – Karta jest przypisana do konta.
- **clients → adress** – Klient ma przypisany jeden adres.
- **clients → employees** – Klient jest przypisany do pracownika.
- **clients → logins** – Klient ma jeden login.
- **employees → branches** – Pracownik jest przypisany do oddziału.
- **loans → clients** – Pożyczka jest przypisana do klienta.
- **login_history → logins** – Historia logowania dotyczy jednego logowania.
- **logins → clients** – Login należy do jednego klienta.
- **transactions → accounts** – Transakcja jest powiązana z kontem nadawcy i odbiorcy.
- **transactions → cards** – Transakcja może dotyczyć karty.
- **transactions → loans** – Transakcja może dotyczyć pożyczki.

### Opis funkcji i procedur

- **SummarizeTransactions(p_client_id INTEGER)**: Podsumowuje transakcje klienta w ostatnim miesiącu, obliczając całkowite wydatki, dochody, dochód netto, liczbę transakcji oraz najczęściej używany typ transakcji.

- **HowLongFromLastLogin(p_login_id INTEGER)**: Zwraca czas (w minutach) od ostatniego logowania użytkownika.

- **UsernameExists(p_username VARCHAR2)**: Sprawdza, czy dany username już istnieje w systemie.

- **IsPasswordHashValid(p_username VARCHAR2, p_password_hash VARCHAR2)**: Sprawdza, czy hash hasła podany przez użytkownika jest prawidłowy w porównaniu do przechowywanego w systemie.

- **UpdateUsername(p_old_username VARCHAR2, p_new_username VARCHAR2)**: Aktualizuje username użytkownika, sprawdzając, czy stary istnieje i czy nowy jest unikalny.

- **PasswordResetControl (Package)**: Pakiet kontrolujący operacje związane z resetowaniem haseł, w tym umożliwiający lub blokujący zmianę hasła, oraz procedury resetowania hasła użytkownika i zablokowanego loginu.

- **AddInterestIfPaymentDelayed(p_loan_id INTEGER)**: Dodaje odsetki do pożyczki, jeśli płatność została opóźniona, obliczając należne odsetki za każdy dzień opóźnienia.

- **GetEmployeeFullName(p_employee_id INTEGER)**: Zwraca pełne imię i nazwisko pracownika na podstawie jego ID.

- **CalculateEmployeeBonus(p_employee_id INTEGER)**: Oblicza bonus pracownika na podstawie transakcji przeprowadzonych przez jego klientów w ostatnim miesiącu.

- **ChangeEmployeeBranch(p_employee_id INTEGER, p_branch_id INTEGER)**: Zmienia oddział pracownika tylko wtedy, gdy nie ma przypisanych klientów.

- **GetClientFullName(p_client_id INTEGER)**: Zwraca pełne imię i nazwisko klienta na podstawie jego ID.

- **GetClientAccounts(p_client_id INTEGER)**: Zwraca listę kont przypisanych do klienta.

- **GetClientCards(p_client_id INTEGER)**: Zwraca listę kart przypisanych do klienta.

- **GetClientLoans(p_client_id INTEGER)**: Zwraca listę pożyczek przypisanych do klienta.

- **GetClientBirthDate(p_client_id INTEGER)**: Zwraca datę urodzenia klienta na podstawie jego numeru PESEL.

- **CheckPeselLegalAge(p_pesel VARCHAR2)**: Sprawdza, czy klient ma legalny wiek (18 lat lub więcej) na podstawie numeru PESEL.

- **GetClientGender(p_client_id INTEGER)**: Zwraca płeć klienta na podstawie jego numeru PESEL.

- **CheckPeselChecksum(p_pesel VARCHAR2)**: Sprawdza, czy numer PESEL jest poprawny pod względem sumy kontrolnej.

- **GetFullAddress(p_address_id INTEGER)**: Zwraca pełny adres na podstawie ID adresu.

- **GetTotalBalance(p_client_id INTEGER)**: Zwraca całkowity stan konta klienta, sumując saldo wszystkich jego kont.

### Opis wyzwalaczy

- **CheckTransactionConstraints** – Wyzwalacz sprawdza poprawność danych przed wstawieniem lub aktualizowaniem rekordów w tabeli transactions. W zależności od typu transakcji (np. karta, płatność pożyczki, depozyt, przelew wewnętrzny/zewnętrzny), sprawdza, które pola muszą być puste lub wypełnione. Jeśli warunki są naruszone, generuje błąd.

- **AfterInsertFailVerification** – Po dodaniu rekordu w tabeli login_history (np. po nieudanym logowaniu) wyzwalacz liczy liczbę kolejnych nieudanych prób logowania. Jeśli użytkownik osiągnie 3 nieudane próby, konto jest zablokowane.

- **BeforeInsertLogin** – Przed dodaniem nowego loginu w tabeli logins wyzwalacz sprawdza, czy w bazie nie istnieje już login o podanej nazwie użytkownika. Jeśli istnieje, zgłasza błąd.

- **AfterInsertOrUpdateLogin** – Po dodaniu lub zaktualizowaniu rekordu w tabeli logins wyzwalacz wstawia nowy rekord do tabeli login_history, zapisując dane logowania (data, adres IP, status).

- **PreventDirectPasswordUpdate** – Przed aktualizacją kolumny password_hash w tabeli logins wyzwalacz sprawdza, czy zmiana hasła jest dozwolona. Jeśli nie, generuje błąd, nakazując użycie odpowiedniej procedury do zmiany hasła.

- **BeforeInsertClient** – Przed dodaniem nowego klienta w tabeli clients wyzwalacz sprawdza, czy numer PESEL jest unikalny. Jeśli numer już istnieje, generuje błąd.

- **BeforeInsertOrUpdateClientPhone** – Przed dodaniem lub zaktualizowaniem rekordu w tabeli clients wyzwalacz sprawdza, czy numer telefonu jest w poprawnym formacie (9 cyfr).

- **BeforeInsertOrUpdateClientEmail** – Przed dodaniem lub zaktualizowaniem rekordu w tabeli clients wyzwalacz sprawdza, czy adres e-mail jest w poprawnym formacie.

- **BeforeInsertOrUpdateClientPesel** – Przed dodaniem lub zaktualizowaniem rekordu w tabeli clients wyzwalacz sprawdza, czy numer PESEL jest poprawny (za pomocą funkcji CheckPeselChecksum).

- **BeforeInsertOrUpdateClientAge** – Przed dodaniem lub zaktualizowaniem rekordu w tabeli clients wyzwalacz sprawdza, czy klient ma co najmniej 18 lat, wykorzystując funkcję CHECKPESELLEGALAGE.

- **CheckAndUpdateLoanInterest** – Po dodaniu rekordu w tabeli transactions (w przypadku płatności pożyczki) wyzwalacz aktualizuje kwotę pożyczki w tabeli loans i uruchamia procedurę do naliczania odsetek, jeśli płatność jest opóźniona.

- **UpdateAccountBalancesAfterTransaction** – Po dodaniu rekordu w tabeli transactions wyzwalacz aktualizuje saldo konta, uwzględniając różne rodzaje transakcji: płatności kartą, przelewy wewnętrzne, wypłaty, depozyty i przelewy zewnętrzne.

## Wykorzystanie bazy danych w rzeczywistym projekcie

Celem było zaprojektowanie aplikacji WEB banku. Pomysłem było stworzenie serwera, który byłby pośrednikiem pomiędzy frontendem a bazą danych aby obsługiwać zapytania klientów.

### Użyte technologie

- React JS i tailwind CSS
- Node JS
- oracledb - biblioteka do połączenia z bazą danych Oracle

### Co się udało zaimplementować?

- system logowania z weryfikacją hasła
- wybór konta użytkownika aby sprawdzić jakie ma środki oraz tranzakcje
- pobieranie danych osobowych użytkownika
- sprawdzenie ilości pieniędzy na obu kontach
- sprawdzenie podstawowych statystyk miesięcznych wydatków

### Strona główna

![alt text](/images/HomePage.png)

### Strona logowania

![alt text](/images/LoginPage.png)
Jeżeli użytkownik podał złe dane logowania otrzymywał komunikat aby jeszcze raz wpisać hasło. Serwer zwracał wartość 0 albo wartość id_client jeżeli hasło było poprawne. Bezpieczeństwo takiego rozwiązania oczywiście było niepoważne. Aby zalogować się do UserBoard wystarczyło dla strony login postawić własny serwer który dla ścieżki http://localhost:5000/api/check-password zwracał by jakąś inną liczbę niż 0.

### Zły login

![alt text](/images/WrongLogin.png)

### Strona indywidualna użytkownika

![alt text](/images/UserBoard.png)

Użytkownik mógł sprawdzić swoje ostatnie transakcje dla danego konta (wyboru dokonywał poprzez przyciski: konto {nr_id_konta}).
Mógł sprawdzić również ile ma pieniędzy do dyspozycji oraz podsumowanie statystyk swoich ostatnich wydatków za pomocą elementu Carousel. Strona informowała również jak użytkownik się nazywa (w prawym górnym rogu).

## Opis kodu i funkcji serwer.js

### getOracleConnection()

- Funkcja asynchroniczna, która nawiązuje połączenie z bazą danych Oracle przy użyciu dostarczonych danych logowania (użytkownik, hasło, connectString). Zwraca obiekt połączenia do bazy danych.

### /api/get-transactions (GET)

- Funkcja odpowiada za pobranie transakcji dla zalogowanego użytkownika. Sprawdza, czy użytkownik jest zalogowany, a następnie wykonuje zapytanie do bazy danych, aby pobrać transakcje, w których użytkownik był odbiorcą lub nadawcą.

### /login (POST)

- Funkcja loguje użytkownika. Zapisuje identyfikator użytkownika (userId) oraz jego adres IP, który jest pobierany z nagłówka x-forwarded-for lub req.connection.remoteAddress. Zwraca odpowiedź z komunikatem o pomyślnym logowaniu oraz adresem IP.

### /api/get-fullname (GET)

- Funkcja pobiera pełne imię i nazwisko klienta na podstawie jego identyfikatora (loggedInUserId) poprzez wywołanie procedury składowanej GetClientFullName w bazie danych.

### /api/get-balances (GET)

- Funkcja pobiera sumę sald klienta. Wywołuje procedurę GettotalBalace, która zwraca całkowity bilans konta klienta.

### /api/check-password (POST)

- Funkcja sprawdza poprawność hasła użytkownika. Na podstawie loginu i hasła (zakodowanego) wykonuje zapytanie w bazie danych do procedury IsPasswordHashValid, która sprawdza, czy hasło jest poprawne. Jeśli hasło jest niepoprawne, zwraca status 401, a jeśli jest poprawne – zwraca status 200 i zapisuje userId w zmiennej loggedInUserId.

### /api/client-accounts (GET)

- Funkcja pobiera listę kont klienta, wywołując funkcję GetClientAccounts w bazie danych. Dla zalogowanego użytkownika (loggedInUserId) zwraca dane dotyczące konta.

### /api/get-summarize (GET)

- Funkcja pobiera podsumowanie transakcji klienta, wywołując procedurę SummarizeTransactions, która generuje podsumowanie na podstawie transakcji powiązanych z kontem klienta.

### /api/account/:accountName (GET)

- Funkcja pobiera transakcje dla konkretnego konta użytkownika. Zwraca transakcje, w których konto o nazwie accountName było nadawcą lub odbiorcą.

## Implementacja w React

Niestety duża część danych była zapisywana w pamięci strony. Nie powinno się tak robić ze względów bezpieczeństwa, natomiast było to łatwiejsze w implementacji. Kożystaliśmy ze zwykłych funkcji fetch do pobierania danych oraz z useEffect() do odświeżania informacji.

## Autorzy

- **_Michał Dobrowolski_**
- **_Maciej Matias_**
