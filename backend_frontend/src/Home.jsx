import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
function Home() {
  const navigate = useNavigate();

  // Funkcja do nawigacji
  const goToLogin = () => {
    navigate("./login"); // Nawigacja na stronę logowania
  };

  return (
    <div className="h-screen flex flex-col">
      <div className="bg-slate-700 w-full h-12 flex items-center space-x-4">
        <p className="text-lg ml-3 px-3 text-slate-200 bg-slate-800 border rounded-md border-slate-800">
          DB==&gt;
        </p>
        <div className="flex-auto w-14"></div>
        <div>
          <input
            type="text"
            id="small-input"
            placeholder="Czego szukasz?"
            className=" hidden sm:block  h-[80%] p-2 w-34 text-gray-900 border border-gray-800 rounded-lg  text-xs focus:ring-blue-500 focus:border-blue-500"
          />
        </div>
        <button className="bg-transparent h-[70%] text-gray-200 px-5 border rounded-md border-slate-700 hover:text-gray-400">
          Oferta
        </button>
        <button className="bg-transparent h-[70%] text-gray-200 px-5 border rounded-md border-slate-700 hover:text-gray-400">
          Pomoc i kontakt
        </button>
      </div>
      <div className="bg-slate-100 h-full flex justify-center items-center flex-col">
        <div className=" bg-slate-200 p-10 rounded-xl flex justify-center items-center flex-col">
          <p className=" text-4xl  rounded-lg p-3">Witaj w Dobrym Banku</p>
          <button
            onClick={goToLogin}
            className="bg-slate-100 rounded-lg p-3 border hover:border-slate-500"
          >
            Zaloguj
          </button>
        </div>
      </div>
    </div>
  );
}
export default Home;
