// ═══════════════════════════════════════════════════════════
// WORKER SCREENS — Add this entire file as:
// smart_waste_app/lib/worker_screens.dart
// ═══════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

const String workerBaseUrl = "http://localhost:3000";

// ═══════════════════════════════════════════
// SCREEN 1: WORKER LOGIN
// ═══════════════════════════════════════════
class WorkerLoginScreen extends StatefulWidget {
  const WorkerLoginScreen({super.key});

  @override
  State<WorkerLoginScreen> createState() => _WorkerLoginScreenState();
}

class _WorkerLoginScreenState extends State<WorkerLoginScreen> {
  final workerIdCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  bool isLoading = false;
  String errorMsg = "";

  Future<void> login() async {
    if (workerIdCtrl.text.isEmpty || phoneCtrl.text.isEmpty) {
      setState(() => errorMsg = "Please fill in all fields");
      return;
    }

    setState(() {
      isLoading = true;
      errorMsg = "";
    });

    try {
      final response = await http.post(
        Uri.parse("$workerBaseUrl/api/worker-login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "worker_id": int.parse(workerIdCtrl.text.trim()),
          "phone": phoneCtrl.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => WorkerDashboard(
                workerId: data["worker_id"],
                workerName: data["name"],
                areaId: data["area_id"],
              ),
            ),
          );
        }
      } else {
        setState(() => errorMsg = data["error"] ?? "Login failed");
      }
    } catch (e) {
      setState(() => errorMsg = "Error: ${e.toString()}");
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.local_shipping, size: 48, color: Colors.orange.shade700),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Worker Login",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Enter your worker credentials",
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 32),

                    // Worker ID
                    TextField(
                      controller: workerIdCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Worker ID",
                        prefixIcon: const Icon(Icons.badge),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.grey[50],
                        hintText: "e.g. 1",
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Phone
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: "Phone Number",
                        prefixIcon: const Icon(Icons.phone),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.grey[50],
                        hintText: "e.g. 9999999999",
                      ),
                    ),

                    if (errorMsg.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red.shade700, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                errorMsg,
                                style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                "Login & Start Route",
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════
// SCREEN 2: WORKER DASHBOARD (Route List + GPS)
// ═══════════════════════════════════════════
class WorkerDashboard extends StatefulWidget {
  final int workerId;
  final String workerName;
  final int areaId;

  const WorkerDashboard({
    super.key,
    required this.workerId,
    required this.workerName,
    required this.areaId,
  });

  @override
  State<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends State<WorkerDashboard> {
  List<dynamic> stops = [];
  bool loadingStops = true;
  bool gpsActive = false;
  Timer? gpsTimer;
  Position? currentPosition;
  String gpsStatus = "GPS Off";
  int completedStops = 0;

  @override
  void initState() {
    super.initState();
    fetchRoute();
    startGPS();
  }

  @override
  void dispose() {
    gpsTimer?.cancel();
    super.dispose();
  }

  // Fetch today's scheduled route for this worker's area
  Future<void> fetchRoute() async {
    setState(() => loadingStops = true);
    try {
      final response = await http.get(
        Uri.parse("$workerBaseUrl/api/route/${widget.areaId}"),
      );
      final data = jsonDecode(response.body);
      setState(() {
        stops = data;
        completedStops = stops.where((s) => s["status"] == "Collected").length;
        loadingStops = false;
      });
    } catch (e) {
      setState(() => loadingStops = false);
    }
  }

  // Start streaming GPS every 5 seconds
  Future<void> startGPS() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => gpsStatus = "GPS Permission Denied");
      return;
    }

    setState(() {
      gpsActive = true;
      gpsStatus = "GPS Active ●";
    });

    // Send location immediately
    await sendLocation();

    // Then every 5 seconds
    gpsTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      await sendLocation();
    });
  }

  Future<void> sendLocation() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() => currentPosition = pos);

      await http.post(
        Uri.parse("$workerBaseUrl/api/update-location"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "worker_id": widget.workerId,
          "lat": pos.latitude,
          "lon": pos.longitude,
          "area_id": widget.areaId,
        }),
      );
    } catch (e) {
      // Silent fail — will retry in 5 seconds
    }
  }

  // Mark a stop as collected
  Future<void> markCollected(int requestId, int index) async {
    try {
      final response = await http.post(
        Uri.parse("$workerBaseUrl/api/mark-collected"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "request_id": requestId,
          "worker_id": widget.workerId,
          "actual_condition": stops[index]["waste_condition"],
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        setState(() {
          stops[index]["status"] = "Collected";
          completedStops++;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("✅ Stop ${index + 1} marked as collected!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // Show dialog to confirm collection with actual waste condition
  void showCollectDialog(int requestId, int index) {
    String actualCondition = stops[index]["waste_condition"] ?? "Dry";
    final conditions = ["Dry", "Wet", "Mixed", "Hazardous"];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade700),
              const SizedBox(width: 8),
              const Text("Mark as Collected"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Stop ${index + 1}: ${stops[index]["user_name"]}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                "Declared: ${stops[index]["waste_condition"]}",
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 16),
              const Text(
                "Actual waste condition:",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: conditions.map((c) {
                  final sel = actualCondition == c;
                  return GestureDetector(
                    onTap: () => setDialogState(() => actualCondition = c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: sel ? Colors.green.shade700 : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: sel
                              ? Colors.green.shade700
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(
                          color: sel ? Colors.white : Colors.grey[700],
                          fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (actualCondition != stops[index]["waste_condition"]) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "Condition mismatch! A charge may be applied.",
                          style: TextStyle(
                              color: Colors.orange.shade800, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                markCollected(requestId, index);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text("Confirm Collected"),
            ),
          ],
        ),
      ),
    );
  }

  String formatETA(String? etaStr) {
    if (etaStr == null) return "--:--";
    try {
      final dt = DateTime.parse(etaStr).toLocal();
      final h = dt.hour.toString().padLeft(2, "0");
      final m = dt.minute.toString().padLeft(2, "0");
      return "$h:$m";
    } catch (_) {
      return "--:--";
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalStops = stops.length;
    final progress = totalStops > 0 ? completedStops / totalStops : 0.0;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("${widget.workerName}'s Route"),
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          // GPS status indicator
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: gpsActive ? Colors.green.shade700 : Colors.red.shade700,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  gpsActive ? Icons.gps_fixed : Icons.gps_off,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 4),
                Text(
                  gpsActive ? "GPS On" : "GPS Off",
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
      body: loadingStops
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Progress header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.orange.shade700,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "$completedStops / $totalStops stops completed",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            "Area ${widget.areaId}",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.orange.shade300,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),

                // GPS info bar
                if (currentPosition != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    color: Colors.green.shade50,
                    child: Row(
                      children: [
                        Icon(Icons.location_on,
                            size: 14, color: Colors.green.shade700),
                        const SizedBox(width: 4),
                        Text(
                          "Lat: ${currentPosition!.latitude.toStringAsFixed(4)}, "
                          "Lon: ${currentPosition!.longitude.toStringAsFixed(4)}",
                          style: TextStyle(
                              fontSize: 12, color: Colors.green.shade700),
                        ),
                        const Spacer(),
                        Text(
                          "Updating every 5s",
                          style: TextStyle(
                              fontSize: 11, color: Colors.green.shade600),
                        ),
                      ],
                    ),
                  ),

                // Stop list
                Expanded(
                  child: stops.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox,
                                  size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                "No scheduled stops today",
                                style: TextStyle(
                                    color: Colors.grey[600], fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Route generates at 7 AM",
                                style: TextStyle(
                                    color: Colors.grey[400], fontSize: 13),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: fetchRoute,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: stops.length,
                            itemBuilder: (ctx, i) {
                              final stop = stops[i];
                              final isCollected =
                                  stop["status"] == "Collected";

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isCollected
                                        ? Colors.green.shade300
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      // Stop number circle
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: isCollected
                                              ? Colors.green.shade700
                                              : Colors.orange.shade700,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: isCollected
                                              ? const Icon(Icons.check,
                                                  color: Colors.white, size: 20)
                                              : Text(
                                                  "${stop["route_order_number"]}",
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      // Stop details
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              stop["user_name"] ?? "Unknown",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              stop["address"] ?? "No address",
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                _tag(stop["waste_size"],
                                                    Colors.blue),
                                                const SizedBox(width: 6),
                                                _tag(stop["waste_condition"],
                                                    Colors.purple),
                                                const Spacer(),
                                                Icon(Icons.access_time,
                                                    size: 12,
                                                    color: Colors.grey[500]),
                                                const SizedBox(width: 2),
                                                Text(
                                                  formatETA(stop[
                                                      "estimated_arrival_time"]),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[600],
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),

                                      // Collect button
                                      if (!isCollected)
                                        ElevatedButton(
                                          onPressed: () => showCollectDialog(
                                              stop["request_id"], i),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.green.shade700,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: const Text("Collect",
                                              style: TextStyle(fontSize: 13)),
                                        )
                                      else
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            "Done ✓",
                                            style: TextStyle(
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),

                // End Route button
                if (totalStops > 0 && completedStops == totalStops)
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          gpsTimer?.cancel();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WorkerLoginScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.flag),
                        label: const Text(
                          "End Route — All Done! 🎉",
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _tag(String? label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label ?? "-",
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}