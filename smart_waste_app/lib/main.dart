// // import 'package:flutter/material.dart';
// // import 'package:geolocator/geolocator.dart';
// // import 'package:http/http.dart' as http;
// // import 'dart:convert';

// // void main() {
// //   runApp(MyApp());
// // }

// // class MyApp extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       home: RegisterScreen(),
// //     );
// //   }
// // }

// // class RegisterScreen extends StatelessWidget {
// //   final TextEditingController nameCtrl = TextEditingController();
// //   final TextEditingController phoneCtrl = TextEditingController();

// //   Future<void> register() async {
// //     // Ask permission + get location
// //     await Geolocator.requestPermission();
// //     Position pos = await Geolocator.getCurrentPosition(
// //       desiredAccuracy: LocationAccuracy.high,
// //     );

// //     await http.post(
// //     Uri.parse("http://192.168.56.1:3000/api/register"),
// //       headers: {"Content-Type": "application/json"},
// //       body: jsonEncode({
// //         "name": nameCtrl.text,
// //         "phone": phoneCtrl.text,
// //         "lat": pos.latitude,
// //         "lon": pos.longitude,
// //       }),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: Text("Register")),
// //       body: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           children: [
// //             TextField(
// //               controller: nameCtrl,
// //               decoration: InputDecoration(labelText: "Name"),
// //             ),
// //             TextField(
// //               controller: phoneCtrl,
// //               decoration: InputDecoration(labelText: "Phone"),
// //               keyboardType: TextInputType.phone,
// //             ),
// //             SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: register,
// //               child: Text("Register"),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // import 'package:flutter/material.dart';
// // import 'package:geolocator/geolocator.dart';
// // import 'package:http/http.dart' as http;
// // import 'dart:convert';

// // void main() {
// //   runApp(MyApp());
// // }

// // class MyApp extends StatelessWidget {
// //   MyApp({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       home: RegisterScreen(),
// //     );
// //   }
// // }

// // class RegisterScreen extends StatelessWidget {
// //   RegisterScreen({super.key});

// //   final TextEditingController nameCtrl = TextEditingController();
// //   final TextEditingController phoneCtrl = TextEditingController();

// //   Future<void> register() async {
// //     await Geolocator.requestPermission();

// //     Position pos = await Geolocator.getCurrentPosition(
// //       desiredAccuracy: LocationAccuracy.high,
// //     );

// //     await http.post(
// //       Uri.parse("http://192.168.56.1:3000/api/register"),
// //       headers: {"Content-Type": "application/json"},
// //       body: jsonEncode({
// //         "name": nameCtrl.text,
// //         "phone": phoneCtrl.text,
// //         "lat": pos.latitude,
// //         "lon": pos.longitude,
// //       }),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: const Text("Register")),
// //       body: Padding(
// //         padding: const EdgeInsets.all(16),
// //         child: Column(
// //           children: [
// //             TextField(
// //               controller: nameCtrl,
// //               decoration: const InputDecoration(labelText: "Name"),
// //             ),
// //             TextField(
// //               controller: phoneCtrl,
// //               decoration: const InputDecoration(labelText: "Phone"),
// //               keyboardType: TextInputType.phone,
// //             ),
// //             const SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: register,
// //               child: const Text("Register"),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: RegisterScreen(),
//     );
//   }
// }

// class RegisterScreen extends StatelessWidget {
//   final TextEditingController nameCtrl = TextEditingController();
//   final TextEditingController phoneCtrl = TextEditingController();

//   Future<void> register() async {
//     // Ask permission + get location
//      print("REGISTER BUTTON CLICKED");

//     await Geolocator.requestPermission();
//     Position pos = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );

//     await http.post(
//      Uri.parse("http://192.168.56.1:3000/api/register"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "name": nameCtrl.text,
//         "phone": phoneCtrl.text,
//         "lat": pos.latitude,
//         "lon": pos.longitude,
//       }),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Register")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             TextField(
//               controller: nameCtrl,
//               decoration: InputDecoration(labelText: "Name"),
//             ),
//             TextField(
//               controller: phoneCtrl,
//               decoration: InputDecoration(labelText: "Phone"),
//               keyboardType: TextInputType.phone,
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: register,
//               child: Text("Register"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';

// ─────────────────────────────────────────
// ⚠️  CHANGE THIS to your computer's IP address
// Find it by running: ipconfig (Windows) or ifconfig (Mac/Linux)
// Example: "http://192.168.1.5:3000"
// If testing on same machine web browser: use "http://localhost:3000"
// ─────────────────────────────────────────
const String baseUrl = "http://localhost:3000";

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Waste Collection',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const RegisterScreen(),
    );
  }
}

// ═══════════════════════════════════════════
// SCREEN 1: REGISTER
// ═══════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  bool isLoading = false;
  String errorMsg = "";

  Future<void> register() async {
    if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty) {
      setState(() => errorMsg = "Please fill in all fields");
      return;
    }

    setState(() {
      isLoading = true;
      errorMsg = "";
    });

    try {
      // Get GPS location
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          errorMsg = "Location permission denied. Please allow location access.";
          isLoading = false;
        });
        return;
      }

      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Send to backend
      final response = await http.post(
        Uri.parse("$baseUrl/api/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": nameCtrl.text.trim(),
          "phone": phoneCtrl.text.trim(),
          "lat": pos.latitude,
          "lon": pos.longitude,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        // Navigate to QR screen
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QRScreen(
                qrBase64: data["qr"],
                userName: nameCtrl.text.trim(),
                userId: data["user_id"],
                areaId: data["area_id"],
              ),
            ),
          );
        }
      } else {
        setState(() => errorMsg = data["error"] ?? "Registration failed");
      }
    } catch (e) {
      setState(() => errorMsg = "Error: ${e.toString()}");
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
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
                    // Logo / Icon
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.delete_outline, size: 48, color: Colors.green.shade700),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Smart Waste Collection",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Register to get started",
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 32),

                    // Name field
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Phone field
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: "Phone Number",
                        prefixIcon: const Icon(Icons.phone),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Error message
                    if (errorMsg.isNotEmpty)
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

                    const SizedBox(height: 16),

                    // Register button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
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
                            : const Text("Register & Get QR Code", style: TextStyle(fontSize: 16)),
                      ),
                    ),

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            "Your GPS location will be used to assign your area",
                            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                          ),
                        ),
                      ],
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
// SCREEN 2: QR CODE DISPLAY
// ═══════════════════════════════════════════
class QRScreen extends StatelessWidget {
  final String qrBase64;
  final String userName;
  final int userId;
  final int areaId;

  const QRScreen({
    super.key,
    required this.qrBase64,
    required this.userName,
    required this.userId,
    required this.areaId,
  });

  @override
  Widget build(BuildContext context) {
    // Convert base64 to image bytes
    // qrBase64 comes as: "data:image/png;base64,iVBORw0KGgo..."
    final String base64Data = qrBase64.contains(",")
        ? qrBase64.split(",")[1]
        : qrBase64;
    final Uint8List imageBytes = base64Decode(base64Data);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Your QR Code"),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        // Success icon
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.check_circle, color: Colors.green.shade700, size: 40),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Welcome, $userName!",
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Registration Successful",
                          style: TextStyle(color: Colors.green.shade700, fontSize: 14),
                        ),
                        const SizedBox(height: 24),

                        // QR Code image
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Image.memory(
                            imageBytes,
                            width: 220,
                            height: 220,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Show this QR to the waste collector",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Info chips
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _infoChip(Icons.person, "ID: $userId"),
                            const SizedBox(width: 8),
                            _infoChip(Icons.map, "Area: $areaId"),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Request Pickup Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PickupRequestScreen(
                            userId: userId,
                            areaId: areaId,
                            userName: userName,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.local_shipping),
                    label: const Text("Request Waste Pickup", style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Back button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text("Back to Register"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green.shade700,
                      side: BorderSide(color: Colors.green.shade700),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.green.shade700),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 13, color: Colors.green.shade700)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════
// SCREEN 3: PICKUP REQUEST
// ═══════════════════════════════════════════
class PickupRequestScreen extends StatefulWidget {
  final int userId;
  final int areaId;
  final String userName;

  const PickupRequestScreen({
    super.key,
    required this.userId,
    required this.areaId,
    required this.userName,
  });

  @override
  State<PickupRequestScreen> createState() => _PickupRequestScreenState();
}

class _PickupRequestScreenState extends State<PickupRequestScreen> {
  String wasteSize = "Small";
  String wasteCondition = "Dry";
  bool isLoading = false;
  bool submitted = false;
  String errorMsg = "";

  final wasteSizes = ["Small", "Medium", "Large"];
  final wasteConditions = ["Dry", "Wet", "Mixed", "Hazardous"];

  Future<void> submitRequest() async {
    setState(() {
      isLoading = true;
      errorMsg = "";
    });

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/request-pickup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": widget.userId,
          "area_id": widget.areaId,
          "waste_size": wasteSize,
          "waste_condition": wasteCondition,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        setState(() => submitted = true);
      } else {
        setState(() => errorMsg = data["error"] ?? "Request failed");
      }
    } catch (e) {
      setState(() => errorMsg = "Error: ${e.toString()}");
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Request Pickup"),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: submitted ? _successView() : _formView(),
          ),
        ),
      ),
    );
  }

  Widget _formView() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.delete_sweep, color: Colors.green.shade700, size: 28),
                const SizedBox(width: 10),
                Text(
                  "Pickup Details",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              "Hi ${widget.userName}, tell us about your waste",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 28),

            // Waste Size
            Text(
              "Waste Size",
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800]),
            ),
            const SizedBox(height: 10),
            Row(
              children: wasteSizes.map((size) {
                final selected = wasteSize == size;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => wasteSize = size),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected ? Colors.green.shade700 : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? Colors.green.shade700 : Colors.grey.shade300,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            size == "Small"
                                ? Icons.delete_outline
                                : size == "Medium"
                                    ? Icons.delete
                                    : Icons.delete_forever,
                            color: selected ? Colors.white : Colors.grey,
                            size: 22,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            size,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: selected ? Colors.white : Colors.grey[700],
                              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Waste Condition
            Text(
              "Waste Condition",
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800]),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: wasteConditions.map((condition) {
                final selected = wasteCondition == condition;
                return GestureDetector(
                  onTap: () => setState(() => wasteCondition = condition),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? Colors.green.shade700 : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? Colors.green.shade700 : Colors.grey.shade300,
                      ),
                    ),
                    child: Text(
                      condition,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.grey[700],
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            // Summary box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.green.shade700, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Size: $wasteSize  •  Condition: $wasteCondition",
                      style: TextStyle(color: Colors.green.shade800, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            if (errorMsg.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  errorMsg,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Submit button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : submitRequest,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send),
                label: Text(isLoading ? "Submitting..." : "Submit Pickup Request"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _successView() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle, color: Colors.green.shade700, size: 64),
            ),
            const SizedBox(height: 20),
            const Text(
              "Pickup Requested!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Your pickup has been scheduled.\nThe worker will collect your waste soon.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _detailRow("Size", wasteSize),
                  const Divider(height: 16),
                  _detailRow("Condition", wasteCondition),
                  const Divider(height: 16),
                  _detailRow("Status", "Pending"),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Go back to QR screen
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text("Back to My QR Code"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600])),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green.shade800,
          ),
        ),
      ],
    );
  }
}