import React from "react";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import Home from "./Home";
import Login from "./Login";
import UserBoard from "./UserBoard";

function App() {
  return (
    <Router>
      <Routes>
        <Route path="/" element={<Home />} /> {/* Strona główna */}
        <Route path="/login" element={<Login />} /> {/* Druga strona */}
        <Route path="/login/userboard" element={<UserBoard />} />{" "}
        {/* Druga strona */}
      </Routes>
    </Router>
  );
}

export default App;
