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
//     await Geolocator.requestPermission();
//     Position pos = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );

//     await http.post(
//     Uri.parse("http://192.168.56.1:3000/api/register"),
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

// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: RegisterScreen(),
//     );
//   }
// }

// class RegisterScreen extends StatelessWidget {
//   RegisterScreen({super.key});

//   final TextEditingController nameCtrl = TextEditingController();
//   final TextEditingController phoneCtrl = TextEditingController();

//   Future<void> register() async {
//     await Geolocator.requestPermission();

//     Position pos = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );

//     await http.post(
//       Uri.parse("http://192.168.56.1:3000/api/register"),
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
//       appBar: AppBar(title: const Text("Register")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(
//               controller: nameCtrl,
//               decoration: const InputDecoration(labelText: "Name"),
//             ),
//             TextField(
//               controller: phoneCtrl,
//               decoration: const InputDecoration(labelText: "Phone"),
//               keyboardType: TextInputType.phone,
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: register,
//               child: const Text("Register"),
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

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: RegisterScreen(),
    );
  }
}

class RegisterScreen extends StatelessWidget {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();

  Future<void> register() async {
    // Ask permission + get location
     print("REGISTER BUTTON CLICKED");

    await Geolocator.requestPermission();
    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    await http.post(
     Uri.parse("http://192.168.56.1:3000/api/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": nameCtrl.text,
        "phone": phoneCtrl.text,
        "lat": pos.latitude,
        "lon": pos.longitude,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: phoneCtrl,
              decoration: InputDecoration(labelText: "Phone"),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: register,
              child: Text("Register"),
            ),
          ],
        ),
      ),
    );
  }
}