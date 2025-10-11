// import 'package:flutter/material.dart';

// class NoContentOfflineScreen extends StatelessWidget {
//   const NoContentOfflineScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(32.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: <Widget>[
//               // ส่วนของรูปภาพปลั๊กหลุด (ใช้ Icon แทน หรือใช้ภาพ SVG/PNG)
//               const Icon(
//                 Icons.electric_plug_outlined, // ไอคอนปลั๊ก
//                 size: 100,
//                 color: Colors.blue,
//               ),
//               const SizedBox(height: 40),
              
//               // ข้อความ "No Content Available Offline"
//               const Text(
//                 'No Content Available Offline',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black,
//                 ),
//               ),
//               const SizedBox(height: 16),
              
//               // ข้อความคำแนะนำ
//               const Text(
//                 'Tap "Make available offline" in a file or folder\'s menu to make it available when you are not connected to the internet',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: Colors.grey,
//                 ),
//               ),
//               // สามารถเพิ่มปุ่ม "Go Online" หรือ "Retry" ได้ตามความเหมาะสม
//               // const SizedBox(height: 30),
//               // ElevatedButton(
//               //   onPressed: () {
//               //     // โค้ดสำหรับพยายามเชื่อมต่อใหม่
//               //   },
//               //   child: const Text('Retry Connection'),
//               // ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // วิธีเรียกใช้ใน main.dart หรือที่อื่น:
// /*
// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Offline UI Demo',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//       ),
//       home: const NoContentOfflineScreen(), // ใช้ Widget นี้เป็นหน้าจอหลัก
//     );
//   }
// }
// */