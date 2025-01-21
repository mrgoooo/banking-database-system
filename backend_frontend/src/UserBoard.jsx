import UserMenu from "./UserMenu";
import { useState, useEffect } from "react";
function UserBoard() {
  const [transations, setTransations] = useState([]);
  const [name, setName] = useState("");
  const fetchUsers = async () => {
    try {
      const response = await fetch("http://localhost:5000/api/get-users");
      const data = await response.json();

      if (response.ok) {
        setTransations(data);
      } else {
        console.log("Nie dział");
      }
    } catch (err) {
      console.error("Błąd:", err);
    }
  };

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

  const listItems = () => (
    <ul>
      {transations.length > 0 ? (
        transations.map((user, index) => (
          <li key={index}>
            {user[0]} - {user[1]} {}
          </li>
        ))
      ) : (
        <p>Brak użytkowników do wyświetlenia.</p>
      )}
    </ul>
  );

  useEffect(() => {
    fetchUsers();
    fetchName();
  }, []);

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
          <div className=" p-3border-2 border-neutral-950 flex-auto shadow-2xl">
            FWEFWEF
          </div>
          <div
            className=" hidden sm:block flex-auto w-6 overflow-y-auto [&::-webkit-scrollbar]:w-2
  [&::-webkit-scrollbar-track]:bg-gray-100
  [&::-webkit-scrollbar-thumb]:bg-gray-300
  dark:[&::-webkit-scrollbar-track]:bg-neutral-700
  dark:[&::-webkit-scrollbar-thumb]:bg-neutral-500 border-2 rounded-md "
          >
            <label>Ostatnie Transakcje</label>
            <ul className="overflow-auto">{listItems()}</ul>
          </div>
        </div>
      </div>
    </>
  );
}

export default UserBoard;
