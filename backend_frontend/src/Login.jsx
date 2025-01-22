import React, { useEffect } from "react";
import { useState } from "react";
import { useNavigate } from "react-router-dom";
function Login() {
  const [password, setPassword] = useState("");
  const [login, setLogin] = useState("");
  const [wrongPassword, setWrongPassword] = useState("");

  const [clientid, setClientId] = useState("");

  const [userId, setUserId] = useState("");
  const [message, setMessage] = useState("");

  const handleLoginIP = async () => {
    try {
      const response = await fetch("http://localhost:5000/login", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ userId }),
      });

      const data = await response.json();

      // Wyświetlenie wiadomości zwrotnej
      setMessage(
        `Serwer odpowiedział: ${data.message}. Twój adres IP to: ${data.userIP}`
      );
    } catch (error) {
      console.error("Błąd podczas logowania:", error);
      setMessage("Wystąpił błąd podczas logowania.");
    }
  };

  const navigate = useNavigate();

  const goToLogin = () => {
    navigate("./userboard"); // Nawigacja na stronę logowania
  };

  const handleLogin = async () => {
    const response = await fetch("http://localhost:5000/api/check-password", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ login, password }),
    });

    const result = await response.json();
    if (result.message != "0") {
      console.log({ result });
      goToLogin();
      setClientId(result);
      setWrongPassword("False");
      handleLoginIP();
    } else {
    }
    setWrongPassword("True");
  };

  const handleButtonClick = () => {
    handleLogin();
    console.log("Przycisk kliknięty!");
  };

  function handleLoginChange(e) {
    const value = e.target.value; // Pobierz bieżącą wartość pola input
    setLogin(value); // Zaktualizuj stan login

    if (value.length === 0) {
      // Sprawdź bieżącą długość wartości
      setWrongPassword("False"); // Ustaw stan dla wrongPassword
      console.log("Wrong password:", "False"); // Wypisz wartość w konsoli
    }
  }

  function handlePasswordChange(e) {
    setPassword(e.target.value);
  }

  return (
    <div className="bg-slate-100 h-screen flex items-center flex-col">
      <div className="bg-slate-700 w-full h-12 flex items-center space-x-4">
        <p className="text-lg ml-3 px-3 text-slate-200 bg-slate-800 border rounded-md border-slate-800">
          DB
        </p>
      </div>
      <div className="flex w-full h-full justify-center items-center flex-col">
        <div className="w-64 flex justify-center items-center flex-col border-2 p-5 rounded-lg shadow-xl">
          <h2 className="text-3xl pb-10">Logowanie</h2>
          <input
            placeholder="Login"
            onChange={handleLoginChange}
            className={`appearance-none border-2 rounded w-full py-2 px-4 leading-tight focus:outline-none mb-2  bg-gray-200 ${
              wrongPassword == "True"
                ? "border-red-600 focus:border-red-600" // Styl, gdy hasło ma 8+ znaków
                : "border-gray-200 text-gray-700 focus:border-slate-700" // Domyślny styl
            }`}
            id="inline-full-name"
            type="text"
          ></input>
          <div>
            <input
              onChange={handlePasswordChange} // Zmiana zmiennej `password`
              type="password"
              placeholder="Wpisz hasło..."
              className={`appearance-none border-2 rounded w-full py-2 px-4 leading-tight focus:outline-none  bg-gray-200 ${
                wrongPassword == "True"
                  ? "border-red-600 focus:border-red-600" // Styl, gdy hasło ma 8+ znaków
                  : "border-gray-200 text-gray-700 focus:border-slate-700" // Domyślny styl
              }`}
            />
            <p className="mt-2 text-sm text-gray-500">
              {wrongPassword == "True" ? "Wpisz poprawne dane" : ""}
            </p>
          </div>
          <div className=" w-full mt-4 flex flex-row items-end ">
            <button onClick={handleButtonClick} className="bg-gray-200 p-2">
              Zaloguj
            </button>
          </div>
        </div>
      </div>
      <div />
    </div>
  );
}

export default Login;

<div className="bg-slate-700 w-full h-12 flex items-center space-x-4">
  <p className="text-lg ml-3 px-3 text-slate-200 bg-slate-800 border rounded-md border-slate-800">
    DB
  </p>
</div>;
