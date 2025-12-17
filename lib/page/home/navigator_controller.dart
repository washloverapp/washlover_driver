// // navigation_notifier.dart
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_riverpod/legacy.dart';
// import 'package:google_navigation_flutter/google_navigation_flutter.dart';
//
// // สถานะการนำทางที่แอปจะใช้
// class NavigationState {
//   final bool isGuidanceActive;
//   final String currentManeuverText;
//   final int distanceToDestinationMeters;
//   final LatLng? userLocation;
//   final String statusMessage;
//
//   NavigationState({
//     this.isGuidanceActive = false,
//     this.currentManeuverText = 'Ready to navigate',
//     this.distanceToDestinationMeters = 0,
//     this.userLocation,
//     this.statusMessage = '',
//   });
//
//   NavigationState copyWith({
//     bool? isGuidanceActive,
//     String? currentManeuverText,
//     int? distanceToDestinationMeters,
//     LatLng? userLocation,
//     String? statusMessage,
//   }) {
//     return NavigationState(
//       isGuidanceActive: isGuidanceActive ?? this.isGuidanceActive,
//       currentManeuverText: currentManeuverText ?? this.currentManeuverText,
//       distanceToDestinationMeters: distanceToDestinationMeters ?? this.distanceToDestinationMeters,
//       userLocation: userLocation ?? this.userLocation,
//       statusMessage: statusMessage ?? this.statusMessage,
//     );
//   }
// }
//
// class NavigationNotifier extends StateNotifier<NavigationState> {
//   NavigationNotifier() : super(NavigationState());
//
//   GoogleNavigationViewController? _controller;
//
//   // 1. เมธอดสำหรับเชื่อมต่อ Controller จาก GoogleNavigation Widget
//   Future<void> setController(GoogleNavigationViewController controller) async {
//     _controller = controller;
//     _listenToEvents(); // เริ่มฟังเหตุการณ์ทันทีที่ Controller พร้อม
//     if (!await GoogleMapsNavigator.areTermsAccepted()) {
//       await GoogleMapsNavigator.showTermsAndConditionsDialog('ยืนยันการใช้งาน', 'Washlover Driver');
//     }
//     // ตรวจสอบสิทธิ์ Location ก่อนเสมอ (ใช้ permission_handler)
//     // await Permission.location.request();
//
//     // ตั้งค่า Session
//     await GoogleMapsNavigator.initializeNavigationSession(taskRemovedBehavior: TaskRemovedBehavior.continueService);
//     state = state.copyWith(statusMessage: 'Controller พร้อมใช้งาน');
//   }
//
//   // 2. เมธอดเริ่มต้นการนำทาง
//   Future<void> startNavigation(LatLng start, LatLng end) async {
//     if (_controller == null) {
//       state = state.copyWith(statusMessage: 'ข้อผิดพลาด: Controller ยังไม่พร้อม');
//       return;
//     }
//
//     state = state.copyWith(statusMessage: 'กำลังค้นหาเส้นทาง...');
//
//     final result = await GoogleMapsNavigator.startGuidance();
//   }
//
//   // 3. การฟังเหตุการณ์จาก Navigation SDK
//   void _listenToEvents() {
//     // เหตุการณ์เมื่อผู้ใช้เบี่ยงออกจากเส้นทาง
//     GoogleMapsNavigator.setOnReroutingListener(() {
//       state = state.copyWith(statusMessage: 'กำลังคำนวณเส้นทางใหม่...');
//     });
//
//     // เหตุการณ์เมื่อถึงจุดหมาย
//     GoogleMapsNavigator.setOnArrivalListener((event) {
//       state = state.copyWith(
//         isGuidanceActive: false,
//         statusMessage: 'ถึงจุดหมายแล้ว!',
//         currentManeuverText: 'ถึงจุดหมาย',
//       );
//       print('setOnArrivalListener');
//       print('ถึงจุดหมาย');
//       print(event.waypoint.title);
//       print(event.waypoint);
//       GoogleMapsNavigator.stopGuidance();
//       GoogleMapsNavigator.simulator.pauseSimulation();
//     });
//
//     // เหตุการณ์ข้อมูลการนำทางแบบเรียลไทม์ (ระยะทาง, คำแนะนำ)
//     GoogleMapsNavigator.setNavInfoListener((info) {
//       if (info.navInfo.remainingSteps.isNotEmpty) {
//         final currentSegment = info.navInfo.remainingSteps.first;
//         final nextManeuver = currentSegment.drivingSide; // คำแนะนำการขับรถถัดไป
//
//         state = state.copyWith(
//           distanceToDestinationMeters: info.navInfo.distanceToCurrentStepMeters,
//           currentManeuverText: nextManeuver.name ?? 'ขับต่อไป',
//         );
//       }
//     });
//   }
// }
//
// // Global Provider ที่ Widget จะใช้ในการเข้าถึงสถานะ
// final navigationProvider = StateNotifierProvider<NavigationNotifier, NavigationState>((ref) => NavigationNotifier());
