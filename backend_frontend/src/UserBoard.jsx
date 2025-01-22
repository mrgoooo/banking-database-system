import CarouselDefault from "./Carousel";
import { useState, useEffect } from "react";
import classNames from "classnames";
function UserBoard() {
  const [transations, setTransations] = useState([]);
  const [name, setName] = useState("");

  const fetchName = async () => {
    try {
      const response = await fetch("http://localhost:5000/api/get-fullname");
      const data = await response.json();

      if (response.ok) {
        setName(data);
        console.log(data);
      } else {
        console.log("Nie dział");
      }
    } catch (err) {
      console.error("Błąd:", err);
    }
  };

  const [accounts, setAccounts] = useState([]);
  const [error, setError] = useState(null);

  const fetchAccounts = async () => {
    try {
      const response = await fetch("http://localhost:5000/api/client-accounts");
      const data = await response.json();

      if (response.ok) {
        setAccounts(data);
        console.log(accounts);
      } else {
        console.log("Nie dział");
      }
    } catch (err) {
      console.error("Błąd:", err);
    }
  };

  const formatDate = (isoDate) => {
    const dateObj = new Date(isoDate);
    const year = dateObj.getFullYear();
    const month = String(dateObj.getMonth() + 1).padStart(2, "0");
    const day = String(dateObj.getDate()).padStart(2, "0");
    return `${year}-${month}-${day}`;
  };

  const listItems = () => (
    <ul>
      {transations.length > 0 ? (
        transations.map((user, index) => {
          const isAccountMatch = user[7] === account;

          return (
            <li
              className={classNames("p-4 border-2", {
                "text-green-500": isAccountMatch,
                "text-red-600": !isAccountMatch,
              })}
              key={index}
            >
              {isAccountMatch ? user[7] : null} {user[4]} {""}
              {user[2]} {"zł"} {formatDate(user[3])}
            </li>
          );
        })
      ) : (
        <li>Nie ma transakcji na tym koncie</li>
      )}
    </ul>
  );

  const listAccounts = () => (
    <ul className="flex flex-row justify-center">
      {accounts.length > 0 ? (
        accounts.map((user, index) => (
          <button
            className="p-5 rounded-md bg-slate-400 m-4  hover:bg-slate-600"
            key={index}
            onClick={() => handleAccountClick(user)}
          >
            Konto {user}
          </button>
        ))
      ) : (
        <p>Brak transakcji do wyświetlenia</p>
      )}
    </ul>
  );

  const fetchBalances = async () => {
    try {
      const response = await fetch("http://localhost:5000/api/get-balances");
      const data = await response.json();

      if (response.ok) {
        setBalances(data);
        console.log(accounts);
      } else {
        console.log("Nie dział");
      }
    } catch (err) {
      console.error("Błąd:", err);
    }
  };

  const [balances, setBalances] = useState("");

  const listBalance = () => (
    <div className="bg-slate-400 w-full h-24 rounded-lg flex justify-center items-center hover:bg-slate-600">
      <p className="text-center text-white text-lg">Posiadasz: {balances} zł</p>
    </div>
  );
  const [account, setAccount] = useState("");

  const handleAccountClick = async (user) => {
    try {
      console.log(`Kliknięto konto: ${user}`);
      setAccount(user);

      const response = await fetch(`http://localhost:5000/api/account/${user}`);

      const data = await response.json();
      console.log("Dane konta:", data);
      setTransations(data);

      console.log(data);
    } catch (error) {
      console.error("Błąd podczas obsługi konta:", error);
    }
  };

  useEffect(() => {
    fetchName();
    fetchAccounts();
    fetchBalances();
  }, [account]);

  return (
    <>
      <div className="bg-slate-100 h-screen flex items-center flex-col">
        <div className="bg-slate-700 w-full h-12 flex items-center justify-between">
          <p className="text-lg ml-3 px-3 text-slate-200 bg-slate-800 border rounded-md border-slate-800">
            DB
          </p>
          <p className=" mr-3 text-md text-slate-100 flex">Witaj {name}</p>
        </div>
        <div className="w-full flex flex-auto justify-between  flex-row">
          <div className=" p-3 w-1/2 border-neutral-950  ">
            <h2 className="m-3  text-start text-lg border-2 rounded-lg">
              Twoje wydatki z ostatniego roku
            </h2>
            <div className="h-1/3">
              <CarouselDefault />
            </div>
            <div className="flex flex-col justify-center">
              <p className="m-4  border-2 rounded-lg text-lg">
                Wybierz swoje konto
              </p>
              {listAccounts()}
              {listBalance()}
            </div>
          </div>

          <div
            className=" hidden sm:block flex-auto w-6 overflow-y-auto [&::-webkit-scrollbar]:w-2
  [&::-webkit-scrollbar-track]:bg-gray-100
  [&::-webkit-scrollbar-thumb]:bg-gray-300
  dark:[&::-webkit-scrollbar-track]:bg-neutral-700
  dark:[&::-webkit-scrollbar-thumb]:bg-neutral-500 border-2 rounded-md "
          >
            <label className="text-lg p-7 ">Ostatnie Transakcje</label>
            <ul className="overflow-auto">{listItems()}</ul>
          </div>
        </div>
      </div>
    </>
  );
}

export default UserBoard;
