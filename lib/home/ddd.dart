// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

//   const AndroidInitializationSettings androidInitSettings =
//       AndroidInitializationSettings('@mipmap/ic_launcher');

//   const DarwinInitializationSettings iosInitSettings = DarwinInitializationSettings(
//     requestAlertPermission: true,
//     requestBadgePermission: true,
//     requestSoundPermission: true,
//   );

//   const InitializationSettings initSettings = InitializationSettings(
//     android: androidInitSettings,
//     iOS: iosInitSettings,
//   );

//   await flutterLocalNotificationsPlugin.initialize(
//     initSettings,
//     onDidReceiveNotificationResponse: (NotificationResponse response) {
//       print('Notification tapped with payload: ${response.payload}');
//     },
//   );

//   runApp(MyApp1234(flutterLocalNotificationsPlugin));
// }

// class MyApp1234 extends StatelessWidget {
//   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

//   const MyApp1234(this.flutterLocalNotificationsPlugin, {super.key});

//   void _showNotification() async {
//     print('showNotification called');
//     const AndroidNotificationDetails androidDetails =
//         AndroidNotificationDetails(
//           'channel_id',
//           'channel_name',
//           importance: Importance.max,
//           priority: Priority.high,
//         );

//     const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

//     const NotificationDetails notificationDetails = NotificationDetails(
//       android: androidDetails,
//       iOS: iosDetails,
//     );

//     await flutterLocalNotificationsPlugin.show(
//       0,
//       'แจ้งเตือน',
//       'คุณมีข้อความใหม่',
//       notificationDetails,
//       payload: 'data_payload',
//     );
//     print('1111drgdrgdrgdrg');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         appBar: AppBar(title: const Text('Local Notification')),
//         body: Center(
//           child: ElevatedButton(
//             onPressed: _showNotification,
//             child: const Text('แสดง Notification'),
//           ),
//         ),
//       ),
//     );
//   }
// }
