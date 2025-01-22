import express from "express";
import cors from "cors";
import oracledb from "oracledb";

const app = express();
const PORT = 5000;
app.use(cors());
app.use(express.json());

let loggedInUserId = null;

async function getOracleConnection() {
  return await oracledb.getConnection({
    user: "mdobrow3",
    password: "mdobrow3",
    connectString: "ora4.ii.pw.edu.pl/pdb1.ii.pw.edu.pl",
  });
}

app.get("/api/get-transactions", async (req, res) => {
  let connection;

  try {
    connection = await getOracleConnection();
    const result = await connection.execute(
      "select * from transactions where accounts_reciever_account_id = :account_id or accounts_sender_account_id= :account_id",
      { account_id: loggedInUserId }
    );
    res.status(200).json(result.rows);
  } catch (err) {
    console.error("Błąd bazy danych:", err);
    res
      .status(500)
      .json({ error: "Wystąpił błąd podczas pobierania danych z bazy" });
  } finally {
    if (connection) {
      await connection.close();
    }
  }
});

app.post("/login", (req, res) => {
  const { userId } = req.body;
  const userIP = req.headers["x-forwarded-for"] || req.connection.remoteAddress;
  console.log(`Użytkownik ${userId} zalogował się z adresu IP: ${userIP}`);

  res.status(200).send({ message: "Logowanie udane", userIP });
});

app.get("/api/get-fullname", async (req, res) => {
  let connection;

  try {
    connection = await getOracleConnection();

    const result = await connection.execute(
      `SELECT GetClientFullName(:client_id) AS full_name FROM DUAL`,
      { client_id: loggedInUserId }
    );

    res.status(200).json(result.rows);
  } catch (err) {
    console.error("Błąd bazy danych:", err);
    res
      .status(500)
      .json({ error: "Wystąpił błąd podczas pobierania danych z bazy" });
  } finally {
    if (connection) {
      await connection.close();
    }
  }
});

app.get("/api/get-balances", async (req, res) => {
  let connection;

  try {
    connection = await getOracleConnection();

    const result = await connection.execute(
      `SELECT GettotalBalance(:client_id) AS full_name FROM DUAL`,
      { client_id: loggedInUserId }
    );

    res.status(200).json(result.rows);
  } catch (err) {
    console.error("Błąd bazy danych:", err);
    res
      .status(500)
      .json({ error: "Wystąpił błąd podczas pobierania danych z bazy" });
  } finally {
    if (connection) {
      await connection.close();
    }
  }
});

app.post("/api/check-password", async (req, res) => {
  const { login, password } = req.body;
  console.log({ login });
  console.log({ password });
  let connection;
  try {
    connection = await getOracleConnection();

    const result = await connection.execute(
      `SELECT IsPasswordHashValid(:username, :password_hash) AS is_valid FROM dual`,
      {
        username: login,
        password_hash: password,
      }
    );

    const isValid = result.rows[0];
    console.log(isValid);
    if (isValid == 0) {
      res.status(401).json({ message: "0" });
    } else {
      res.status(200).json({ message: isValid });
      loggedInUserId = isValid[0];
      console.log(loggedInUserId); // fwefwefwefewfwfwfwfewfw
    }
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Błąd serwera." });
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error("Error closing connection:", err);
      }
    }
  }
});

app.get("/api/client-accounts", async (req, res) => {
  let connection;

  try {
    connection = await getOracleConnection();
    const result = await connection.execute(
      "SELECT * FROM TABLE(GetClientAccounts(:client_id))",
      { client_id: loggedInUserId }
    );
    res.status(200).json(result.rows);
  } catch (err) {
    console.error("Błąd bazy danych:", err);
    res
      .status(500)
      .json({ error: "Wystąpił błąd podczas pobierania danych z bazy" });
  } finally {
    if (connection) {
      await connection.close();
    }
  }
});

app.get("/api/get-summarize", async (req, res) => {
  let connection;

  try {
    connection = await getOracleConnection();

    const result = await connection.execute(
      `SELECT SummarizeTransactions(:client_id) AS summary FROM DUAL`,
      { client_id: loggedInUserId }
    );

    res.status(200).json(result.rows);
  } catch (err) {
    console.error("Błąd bazy danych:", err);
    res
      .status(500)
      .json({ error: "Wystąpił błąd podczas pobierania danych z bazy" });
  } finally {
    if (connection) {
      await connection.close();
    }
  }
});

app.get("/api/account/:accountName", async (req, res) => {
  const { accountName } = req.params;

  console.log(accountName);

  let connection;

  try {
    connection = await getOracleConnection();

    const result = await connection.execute(
      `select * from transactions where accounts_reciever_account_id = :new_account_id or accounts_sender_account_id= :new_account_id`,
      { new_account_id: accountName }
    );

    res.status(200).json(result.rows);
  } catch (err) {
    console.error("Błąd bazy danych:", err);
    res
      .status(500)
      .json({ error: "Wystąpił błąd podczas pobierania danych z bazy" });
  } finally {
    if (connection) {
      await connection.close();
    }
  }
});

app.listen(PORT, () => {
  console.log(`Serwer działa na porcie ${PORT}`);
});
