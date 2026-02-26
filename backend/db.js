const { Pool } = require("pg");

const pool = new Pool({
  user: "postgres",
  host: "localhost",
  database: "waste_system",
  password: "vishal.141579",
  port: 5432,
});

module.exports = pool;