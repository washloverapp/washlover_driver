
// import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
// import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:permission_handler/permission_handler.dart';

// void main1() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();

//   // ตั้งค่า Firebase Messaging (for push notifications)
//   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//   runApp(const MyApp());
// }

// // ตัวจัดการ background push notification
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   // เมื่อมี VoIP Push แจ้งสายเข้า
//   showIncomingCall(message.data);
// }

// void showIncomingCall(Map<String, dynamic> data) {
//   // สร้างสายเข้าแบบง่าย ๆ
//   final params = <String, dynamic>{
//     'id': data['call_id'] ?? '12345',
//     'nameCaller': data['caller_name'] ?? 'Caller Name',
//     'appName': 'My Flutter VOIP',
//     'avatar': data['avatar'] ?? '',
//     'handle': data['handle'] ?? '0123456789',
//     'type': 0, // 0 = audio call
//     'duration': 30000,
//     'textAccept': 'Accept',
//     'textDecline': 'Decline',
//     'extra': {'userId': 'user123'},
//     'headers': {'apiKey': 'some_api_key'},
//     'android': {
//       'isCustomNotification': true,
//       'isShowLogo': false,
//       'isShowCallback': true,
//       'isShowMissedCallNotification': true,
//     },
//     'ios': {
//       'iconName': 'AppIcon',
//       'handleType': 'number',
//       'supportsVideo': false,
//     },
//   };

//   FlutterCallkitIncoming.showCallkitIncoming(params as CallKitParams);
// }

// class MyApp extends StatefulWidget {
//   const MyApp({super.key});
//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   late FirebaseMessaging messaging;

//   @override
//   void initState() {
//     super.initState();

//     // ขอ permission แจ้งเตือน
//     requestPermission();

//     messaging = FirebaseMessaging.instance;

//     // ฟัง event push notification ขณะเปิดแอป
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       print('Received message: ${message.messageId}');
//       showIncomingCall(message.data);
//     });

//     // ฟัง event สายเข้า/ปิดสาย
 
//   }

//   Future<void> requestPermission() async {
//     await Permission.notification.request();
//     await Permission.microphone.request();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         appBar: AppBar(title: const Text('Flutter VOIP Incoming Call')),
//         body: Center(child: Text('รอออเด้อเข้า...')),
//       ),
//     );
//   }
// }

