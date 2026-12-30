// @bun
// src/index.ts
import { Database } from "bun:sqlite";
import { randomInt } from "crypto";
var dbPath = "../../../Files/DB_sc-bridge.sqlite";
var db = new Database(dbPath);

class OrderImp {
  symbol = "";
  sl = 0;
  tp = 0;
  entry = 0;
  safeEntry = 0;
  trig = 0;
  mode = 0;
  date = 0;
}
var t_SC_ORDERS = db.query(`create table if not exists SC_ORDERS(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          symbol TEXT,
          sl REAL,
          tp REAL,
          entry REAL,
          safeEntry REAL,
          trig REAL,
          mode INTEGER,
          date INTEGER
        );`);
t_SC_ORDERS.run();
var t_TEST_ORDERS = db.query(`create table if not exists TEST_ORDERS(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          symbol STRING,
          sl number,
          tp number,
          entry number,
          safeEntry number,
          trig number,
          mode number,
          date number
        );`);
t_TEST_ORDERS.run();
var runOrderTest = () => {
  let testOrder = new OrderImp;
  const keys = ["symbol", "sl", "tp", "entry", "trig", "mode"];
  keys.forEach((key) => {
    if (key === "symbol") {
      testOrder[key] = "AUDJPY";
    } else {
      testOrder[key] = randomInt(400);
    }
  });
  testOrder.date = Date.now();
  console.log(testOrder);
  const query = db.query(`insert into TEST_ORDERS (
  symbol,sl,tp,entry,safeEntry,trig,mode,date) values(
    :symbol,:sl,:tp,:entry,:safeEntry,:trig,:mode,:date);`);
  console.log(query.run(...Object.values(testOrder)));
};
var num = (v) => {
  const n = Number(v);
  return Number.isFinite(n) ? n : 0;
};
var insertOrder = (o, tableName) => {
  const query = db.query(`insert into ${tableName}(
  symbol,sl,tp,entry,safeEntry,trig,mode,date) values(
    ?1,?2,?3,?4,?5,?6,?7,?8);`);
  const values = [
    String(o.symbol),
    num(o.sl),
    num(o.tp),
    num(o.entry),
    num(o.safeEntry),
    num(o.trig),
    num(o.mode),
    Date.now()
  ];
  const runQuery = query.run(...values);
  console.log({ ...o, date: values[7] });
  if (runQuery.changes === 1) {
    console.log("order added successfully");
  }
};
var server = Bun.serve({
  hostname: "127.0.0.1",
  port: 3030,
  routes: {
    "/test": {
      GET: (req) => {
        runOrderTest();
        console.log("testing add");
        return new Response("TESTED");
      },
      POST: async (req) => {
        const body = await req.json();
        insertOrder(body, "SC_ORDERS");
        return Response.json("GOT IT");
      }
    }
  },
  fetch(request) {
    return new Response("Welcome to Bun!");
  }
});
console.log("READY TO TAKE IT");
console.log("PORT: ", server.port);
