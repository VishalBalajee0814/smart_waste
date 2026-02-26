const express = require("express");
const http = require("http");
const { Server } = require("socket.io");
const QRCode = require("qrcode");
const { v4: uuid } = require("uuid");
const cors = require("cors");

const app = express();
app.use(express.json());
app.use(cors());

const server = http.createServer(app);
const io = new Server(server);
app.set("io", io);

const db = require("./db");

// REGISTER USER
app.post("/api/register", async (req, res) => {
  const { name, phone, lat, lon } = req.body;

  const area = await db.query(
    `
    SELECT area_id FROM areas
    WHERE ST_Contains(
      boundary_polygon,
      ST_SetSRID(ST_Point($1,$2),4326)
    )
  `,
    [lon, lat]
  );

  if (area.rowCount === 0) {
    return res.status(400).send("Service not available");
  }

  const user = await db.query(
    `
    INSERT INTO users(name, phone, location, area_id)
    VALUES ($1,$2,ST_SetSRID(ST_Point($3,$4),4326),$5)
    RETURNING user_id
  `,
    [name, phone, lon, lat, area.rows[0].area_id]
  );

  const qrData = JSON.stringify({
    user_id: user.rows[0].user_id,
    area_id: area.rows[0].area_id,
    token: uuid(),
  });

  const qr = await QRCode.toDataURL(qrData);

  res.json({ qr });
});

// REQUEST PICKUP
app.post("/api/request-pickup", async (req, res) => {
  await db.query(
    `
    INSERT INTO pickup_requests
    (user_id, area_id, waste_size, waste_condition, status)
    VALUES (1,1,$1,$2,'Pending')
  `,
    [req.body.waste_size, req.body.waste_condition]
  );

  res.send("Pickup requested");
});

// WORKER LOCATION UPDATE
app.post("/api/update-location", async (req, res) => {
  const { worker_id, lat, lon, area_id } = req.body;

  await db.query(
    `
    UPDATE workers
    SET current_location =
    ST_SetSRID(ST_Point($1,$2),4326)
    WHERE worker_id=$3
  `,
    [lon, lat, worker_id]
  );

  app.get("io").emit(`area_${area_id}`, { lat, lon });

  res.send("Location updated");
});

server.listen(3000, () => {
  console.log("✅ Backend running on port 3000");
});