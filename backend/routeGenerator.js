// ─────────────────────────────────────────────────────────────
// routeGenerator.js
// Optimizes daily pickup routes using Nearest Neighbor TSP
// Runs automatically at 7 AM every day via node-cron
// ─────────────────────────────────────────────────────────────

const cron = require("node-cron");
const db = require("./db");

// ── Haversine formula: straight-line distance between 2 GPS points (in km)
function haversineDistance(lat1, lon1, lat2, lon2) {
  const R = 6371; // Earth radius in km
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLon = ((lon2 - lon1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c;
}

// ── Estimate minutes to travel distance (avg 30 km/h in city)
function distanceToMinutes(km) {
  return (km / 30) * 60;
}

// ── Stop duration based on waste size (minutes)
function stopDuration(wasteSize) {
  switch (wasteSize?.toLowerCase()) {
    case "large":
      return 10;
    case "medium":
      return 7;
    default:
      return 5; // small
  }
}

// ── Nearest Neighbor TSP: greedy route optimization
function optimizeRoute(requests) {
  if (requests.length === 0) return [];
  if (requests.length === 1) return requests;

  const unvisited = [...requests];
  const route = [];

  // Start from the first request (or could be worker's location)
  let current = unvisited.splice(0, 1)[0];
  route.push(current);

  while (unvisited.length > 0) {
    let nearestIndex = 0;
    let nearestDist = Infinity;

    for (let i = 0; i < unvisited.length; i++) {
      const dist = haversineDistance(
        current.lat,
        current.lon,
        unvisited[i].lat,
        unvisited[i].lon
      );
      if (dist < nearestDist) {
        nearestDist = dist;
        nearestIndex = i;
      }
    }

    current = unvisited.splice(nearestIndex, 1)[0];
    route.push(current);
  }

  return route;
}

// ── Main route generation function
async function generateDailyRoutes() {
  console.log("🗺️  Generating daily routes...");

  try {
    // Get all pending requests with user GPS coordinates
    const result = await db.query(`
      SELECT 
        pr.request_id,
        pr.area_id,
        pr.waste_size,
        pr.waste_condition,
        ST_X(u.location::geometry) AS lon,
        ST_Y(u.location::geometry) AS lat,
        u.name AS user_name,
        u.address
      FROM pickup_requests pr
      JOIN users u ON pr.user_id = u.user_id
      WHERE pr.status = 'Pending'
      ORDER BY pr.area_id, pr.request_id
    `);

    if (result.rowCount === 0) {
      console.log("📭 No pending requests found.");
      return { message: "No pending requests", routes: [] };
    }

    console.log(`📦 Found ${result.rowCount} pending requests`);

    // Group requests by area_id
    const byArea = {};
    for (const row of result.rows) {
      if (!byArea[row.area_id]) byArea[row.area_id] = [];
      byArea[row.area_id].push(row);
    }

    const allRoutes = [];

    // Process each area separately
    for (const [areaId, requests] of Object.entries(byArea)) {
      console.log(`\n📍 Area ${areaId}: ${requests.length} stops`);

      // Optimize route using TSP
      const optimizedRoute = optimizeRoute(requests);

      // Calculate ETAs starting from 8:00 AM
      const startTime = new Date();
      startTime.setHours(8, 0, 0, 0);
      let currentTime = new Date(startTime);

      for (let i = 0; i < optimizedRoute.length; i++) {
        const stop = optimizedRoute[i];

        // Add travel time from previous stop
        if (i > 0) {
          const prev = optimizedRoute[i - 1];
          const distKm = haversineDistance(prev.lat, prev.lon, stop.lat, stop.lon);
          const travelMins = distanceToMinutes(distKm);
          currentTime = new Date(currentTime.getTime() + travelMins * 60 * 1000);
        }

        const eta = new Date(currentTime);

        // Update database
        await db.query(`
          UPDATE pickup_requests
          SET 
            route_order_number = $1,
            estimated_arrival_time = $2,
            status = 'Scheduled'
          WHERE request_id = $3
        `, [i + 1, eta, stop.request_id]);

        // Add stop duration for next calculation
        const duration = stopDuration(stop.waste_size);
        currentTime = new Date(currentTime.getTime() + duration * 60 * 1000);

        const etaStr = eta.toLocaleTimeString("en-IN", {
          hour: "2-digit",
          minute: "2-digit",
        });

        console.log(
          `  Stop ${i + 1}: ${stop.user_name} | ${stop.waste_size} | ETA: ${etaStr}`
        );

        allRoutes.push({
          stop: i + 1,
          request_id: stop.request_id,
          area_id: parseInt(areaId),
          user_name: stop.user_name,
          waste_size: stop.waste_size,
          waste_condition: stop.waste_condition,
          eta: etaStr,
          lat: stop.lat,
          lon: stop.lon,
        });
      }

      console.log(`  ✅ Area ${areaId} route scheduled (${requests.length} stops)`);
    }

    console.log(`\n✅ Route generation complete! Total stops: ${allRoutes.length}`);
    return { message: "Routes generated successfully", routes: allRoutes };

  } catch (err) {
    console.error("❌ Route generation error:", err.message);
    throw err;
  }
}

// ── Schedule cron job at 7:00 AM every day
function startCronJob() {
  cron.schedule("0 7 * * *", async () => {
    console.log("\n⏰ 7:00 AM — Auto-generating daily routes...");
    await generateDailyRoutes();
  });
  console.log("✅ Cron job scheduled for 7:00 AM daily");
}

module.exports = { generateDailyRoutes, startCronJob };