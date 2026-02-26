
// const express = require("express");
// const http = require("http");
// const { Server } = require("socket.io");
// const QRCode = require("qrcode");
// const { v4: uuid } = require("uuid");
// const cors = require("cors");

// const app = express();
// app.use(express.json());
// app.use(cors());

// const server = http.createServer(app);
// const io = new Server(server, {
//   cors: { origin: "*" }
// });
// app.set("io", io);

// const db = require("./db");

// // ─────────────────────────────────────────
// // REGISTER USER → returns QR code as base64
// // ─────────────────────────────────────────
// app.post("/api/register", async (req, res) => {
//   try {
//     const { name, phone, lat, lon } = req.body;

//     if (!name || !phone || !lat || !lon) {
//       return res.status(400).json({ error: "Missing fields: name, phone, lat, lon required" });
//     }

//     // Find which area this GPS point belongs to
//     const area = await db.query(`
//       SELECT area_id FROM areas
//       WHERE ST_Contains(
//         boundary_polygon,
//         ST_SetSRID(ST_Point($1, $2), 4326)
//       )
//     `, [lon, lat]);

//     if (area.rowCount === 0) {
//       return res.status(400).json({ error: "Service not available in your area" });
//     }

//     const area_id = area.rows[0].area_id;

//     // Check if phone already registered
//     const existing = await db.query(
//       `SELECT user_id FROM users WHERE phone = $1`, [phone]
//     );

//     let user_id;

//     if (existing.rowCount > 0) {
//       // Already exists — update location
//       user_id = existing.rows[0].user_id;
//       await db.query(`
//         UPDATE users SET
//           name = $1,
//           location = ST_SetSRID(ST_Point($2, $3), 4326),
//           area_id = $4
//         WHERE user_id = $5
//       `, [name, lon, lat, area_id, user_id]);
//     } else {
//       // New user — insert
//       const user = await db.query(`
//         INSERT INTO users (name, phone, location, area_id)
//         VALUES ($1, $2, ST_SetSRID(ST_Point($3, $4), 4326), $5)
//         RETURNING user_id
//       `, [name, phone, lon, lat, area_id]);
//       user_id = user.rows[0].user_id;
//     }

//     // Generate QR code data
//     const qrData = JSON.stringify({
//       user_id: user_id,
//       area_id: area_id,
//       token: uuid()
//     });

//     // Generate QR as base64 image (works in Flutter web and mobile)
//     const qr = await QRCode.toDataURL(qrData);

//     res.json({
//       success: true,
//       user_id: user_id,
//       area_id: area_id,
//       qr: qr   // base64 PNG string
//     });

//   } catch (err) {
//     console.error("Register error:", err);
//     res.status(500).json({ error: err.message });
//   }
// });

// // ─────────────────────────────────────────
// // REQUEST PICKUP
// // ─────────────────────────────────────────
// app.post("/api/request-pickup", async (req, res) => {
//   try {
//     const { user_id, area_id, waste_size, waste_condition } = req.body;

//     if (!user_id || !area_id || !waste_size || !waste_condition) {
//       return res.status(400).json({ error: "Missing fields" });
//     }

//     await db.query(`
//       INSERT INTO pickup_requests (user_id, area_id, waste_size, waste_condition, status)
//       VALUES ($1, $2, $3, $4, 'Pending')
//     `, [user_id, area_id, waste_size, waste_condition]);

//     res.json({ success: true, message: "Pickup requested successfully" });

//   } catch (err) {
//     console.error("Pickup request error:", err);
//     res.status(500).json({ error: err.message });
//   }
// });

// // ─────────────────────────────────────────
// // WORKER LOCATION UPDATE
// // ─────────────────────────────────────────
// app.post("/api/update-location", async (req, res) => {
//   try {
//     const { worker_id, lat, lon, area_id } = req.body;

//     await db.query(`
//       UPDATE workers
//       SET current_location = ST_SetSRID(ST_Point($1, $2), 4326)
//       WHERE worker_id = $3
//     `, [lon, lat, worker_id]);

//     // Emit live location to all users in this area
//     app.get("io").emit(`area_${area_id}`, { lat, lon });

//     res.json({ success: true, message: "Location updated" });

//   } catch (err) {
//     console.error("Location update error:", err);
//     res.status(500).json({ error: err.message });
//   }
// });

// // ─────────────────────────────────────────
// // GET USER PICKUP REQUESTS
// // ─────────────────────────────────────────
// app.get("/api/my-requests/:user_id", async (req, res) => {
//   try {
//     const result = await db.query(`
//       SELECT request_id, waste_size, waste_condition, status, area_id
//       FROM pickup_requests
//       WHERE user_id = $1
//       ORDER BY request_id DESC
//     `, [req.params.user_id]);

//     res.json(result.rows);

//   } catch (err) {
//     res.status(500).json({ error: err.message });
//   }
// });

// // ─────────────────────────────────────────
// // HEALTH CHECK
// // ─────────────────────────────────────────
// app.get("/", (req, res) => {
//   res.json({ status: "✅ Smart Waste Backend Running" });
// });

// server.listen(3000, () => {
//   console.log("✅ Backend running on port 3000");
// });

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
const io = new Server(server, {
  cors: { origin: "*" }
});
app.set("io", io);

const db = require("./db");

// ─────────────────────────────────────────
// REGISTER USER → returns QR code as base64
// ─────────────────────────────────────────
app.post("/api/register", async (req, res) => {
  try {
    const { name, phone, lat, lon } = req.body;

    if (!name || !phone || !lat || !lon) {
      return res.status(400).json({ error: "Missing fields: name, phone, lat, lon required" });
    }

    // Find which area this GPS point belongs to
    const area = await db.query(`
      SELECT area_id FROM areas
      WHERE ST_Contains(
        boundary_polygon,
        ST_SetSRID(ST_Point($1, $2), 4326)
      )
    `, [lon, lat]);

    if (area.rowCount === 0) {
      return res.status(400).json({ error: "Service not available in your area" });
    }

    const area_id = area.rows[0].area_id;

    // Check if phone already registered
    const existing = await db.query(
      `SELECT user_id FROM users WHERE phone = $1`, [phone]
    );

    let user_id;

    if (existing.rowCount > 0) {
      // Already exists — update location
      user_id = existing.rows[0].user_id;
      await db.query(`
        UPDATE users SET
          name = $1,
          location = ST_SetSRID(ST_Point($2, $3), 4326),
          area_id = $4
        WHERE user_id = $5
      `, [name, lon, lat, area_id, user_id]);
    } else {
      // New user — insert
      const user = await db.query(`
        INSERT INTO users (name, phone, location, area_id)
        VALUES ($1, $2, ST_SetSRID(ST_Point($3, $4), 4326), $5)
        RETURNING user_id
      `, [name, phone, lon, lat, area_id]);
      user_id = user.rows[0].user_id;
    }

    // Generate QR code data
    const qrData = JSON.stringify({
      user_id: user_id,
      area_id: area_id,
      token: uuid()
    });

    // Generate QR as base64 image (works in Flutter web and mobile)
    const qr = await QRCode.toDataURL(qrData);

    res.json({
      success: true,
      user_id: user_id,
      area_id: area_id,
      qr: qr   // base64 PNG string
    });

  } catch (err) {
    console.error("Register error:", err);
    res.status(500).json({ error: err.message });
  }
});

// ─────────────────────────────────────────
// REQUEST PICKUP
// ─────────────────────────────────────────
app.post("/api/request-pickup", async (req, res) => {
  try {
    const { user_id, area_id, waste_size, waste_condition } = req.body;

    if (!user_id || !area_id || !waste_size || !waste_condition) {
      return res.status(400).json({ error: "Missing fields" });
    }

    await db.query(`
      INSERT INTO pickup_requests (user_id, area_id, waste_size, waste_condition, status)
      VALUES ($1, $2, $3, $4, 'Pending')
    `, [user_id, area_id, waste_size, waste_condition]);

    res.json({ success: true, message: "Pickup requested successfully" });

  } catch (err) {
    console.error("Pickup request error:", err);
    res.status(500).json({ error: err.message });
  }
});

// ─────────────────────────────────────────
// WORKER LOCATION UPDATE
// ─────────────────────────────────────────
app.post("/api/update-location", async (req, res) => {
  try {
    const { worker_id, lat, lon, area_id } = req.body;

    await db.query(`
      UPDATE workers
      SET current_location = ST_SetSRID(ST_Point($1, $2), 4326)
      WHERE worker_id = $3
    `, [lon, lat, worker_id]);

    // Emit live location to all users in this area
    app.get("io").emit(`area_${area_id}`, { lat, lon });

    res.json({ success: true, message: "Location updated" });

  } catch (err) {
    console.error("Location update error:", err);
    res.status(500).json({ error: err.message });
  }
});

// ─────────────────────────────────────────
// GET USER PICKUP REQUESTS
// ─────────────────────────────────────────
app.get("/api/my-requests/:user_id", async (req, res) => {
  try {
    const result = await db.query(`
      SELECT request_id, waste_size, waste_condition, status, area_id
      FROM pickup_requests
      WHERE user_id = $1
      ORDER BY request_id DESC
    `, [req.params.user_id]);

    res.json(result.rows);

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─────────────────────────────────────────
// HEALTH CHECK
// ─────────────────────────────────────────
app.get("/", (req, res) => {
  res.json({ status: "✅ Smart Waste Backend Running" });
});

// ─────────────────────────────────────────
// MANUAL ROUTE GENERATION (for testing)
// GET http://localhost:3000/api/generate-route
// ─────────────────────────────────────────
app.get("/api/generate-route", async (req, res) => {
  try {
    console.log("🔧 Manual route generation triggered...");
    const result = await generateDailyRoutes();
    res.json(result);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─────────────────────────────────────────
// GET SCHEDULED ROUTE FOR AN AREA (worker sees their stops)
// ─────────────────────────────────────────
app.get("/api/route/:area_id", async (req, res) => {
  try {
    const result = await db.query(`
      SELECT 
        pr.request_id,
        pr.route_order_number,
        pr.waste_size,
        pr.waste_condition,
        pr.status,
        pr.estimated_arrival_time,
        u.name AS user_name,
        u.phone AS user_phone,
        u.address,
        ST_X(u.location::geometry) AS lon,
        ST_Y(u.location::geometry) AS lat
      FROM pickup_requests pr
      JOIN users u ON pr.user_id = u.user_id
      WHERE pr.area_id = $1
        AND pr.status = 'Scheduled'
      ORDER BY pr.route_order_number ASC
    `, [req.params.area_id]);

    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─────────────────────────────────────────
// START CRON JOB + SERVER
// ─────────────────────────────────────────
const { generateDailyRoutes, startCronJob } = require("./routeGenerator");
startCronJob();

server.listen(3000, () => {
  console.log("✅ Backend running on port 3000");
  console.log("🔧 Manual trigger: GET http://localhost:3000/api/generate-route");
});