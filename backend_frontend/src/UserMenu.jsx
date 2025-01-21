import React from "react";
import { useState } from "react";
function UserMenu() {
  const [openAvatarDropdown, setAvatar] = useState("");
  setAvatar("kolega");
  return (
    <>
      <div
        className={`absolute ${
          openAvatarDropdown ? "block" : "hidden"
        } bg-slate-800 rounded shadow-md mt-2 space-y-2`}
      >
        <div className="p-4 flex flex-col ">
          <p>elo 320</p>
        </div>
      </div>
    </>
  );
}
export default UserMenu;
