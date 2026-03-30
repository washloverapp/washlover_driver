import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' hide LatLng, InfoWindow;
import 'package:google_navigation_flutter/google_navigation_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:washlover_driver/service/apiUrl.dart';
import 'package:washlover_driver/service/local_storage.dart';
import 'package:washlover_driver/theme/custom_themes.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

final isNavigatorProvider = StateProvider<bool>((ref) => false);
final isOnlineProvider = StateProvider<bool>((ref) => false);
final userLocationProvider = StateProvider<LatLng?>((ref) => null);
final listAllDestinationProvider = StateProvider<List<dynamic>>((ref) => []);
// final listMarkerProvider = StateProvider<List<Marker>>((ref) => []);
// final polylinesProvider = StateProvider<Set<Polyline>>((ref) => {});
final googleMapProvider = StateProvider<GoogleMapController?>((ref) => null);
final destinationProvider = StateProvider<Map<String, dynamic>>((ref) => <String, dynamic>{});
final destinationIndexProvider = StateProvider<int>((ref) => 0);
final jobDetailProvider = StateProvider<Map<String, dynamic>>((ref) => <String, dynamic>{});
final distanceLimitProvider = StateProvider<double>((ref) => 5);
final listDistanceLimitProvider = StateProvider<List<dynamic>>((ref) {
  return [
    {'id': 1, 'value': 5},
    {'id': 2, 'value': 10},
  ];
});
// final currentPositionProvider = StateProvider<Position?>((ref) => null);

//position
final locationMessageProvider = StateProvider<String>((ref) => '');

class LocationState {
  final bool isLoading;
  final String message;
  final Position? position;
  final String? address;

  LocationState({
    this.isLoading = false,
    this.message = 'กดปุ่มเพื่อค้นหาตำแหน่ง...', // Initial message in Thai
    this.position,
    this.address,
  });

  LocationState copyWith({bool? isLoading, String? message, Position? position, String? address}) {
    return LocationState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      position: position ?? this.position,
      address: address,
    );
  }
}

// --- 2. STATE NOTIFIER (BUSINESS LOGIC) ---

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(LocationState(isLoading: true, message: 'กำลังโหลดตำแหน่งอัตโนมัติ...')) {
    // getCurrentLocation(); // Auto-load location on startup
  }

  /// Helper to construct a readable address from a Placemark.
  /// Parts should be in the order: Street, Sub-District (SubLocality),
  /// District (Locality), Province (Administrative Area), Postal Code, Country.
  String _formatAddress(Placemark p) {
    // Collect non-empty/non-null parts in desired Thai format order (specifics vary)
    final parts = [
      p.street,
      p.subLocality, // ตำบล / แขวง
      // p.locality,    // อำเภอ / เขต
      // p.administrativeArea, // จังหวัด
      // p.postalCode,
      // p.country
    ].where((part) => part != null && part.isNotEmpty).toList();

    // Join parts with comma and space
    return parts.join(', ');
  }

  /// Translates coordinates into a human-readable address in the Thai locale.
  Future<void> _getAddressFromPosition(Position position) async {
    state = state.copyWith(message: 'กำลังแปลพิกัดเป็นที่อยู่...');

    try {
      await setLocaleIdentifier('th_TH');
      // *** CRITICAL STEP: Set the localeIdentifier to 'th_TH' for Thai localization ***
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
        // localeIdentifier: 'th_TH',
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String formattedAddress = _formatAddress(place);

        // Final Success State
        state = state.copyWith(
          isLoading: false,
          message: 'ค้นหาตำแหน่งและที่อยู่สำเร็จแล้ว!',
          address: formattedAddress,
        );
      } else {
        // Position was found, but geocoding failed
        state = state.copyWith(
          isLoading: false,
          message: 'พบพิกัดแล้ว แต่ไม่สามารถแปลเป็นที่อยู่ได้.',
          address: 'ไม่พบที่อยู่.',
        );
      }
    } catch (e) {
      // Error in geocoding step
      state = state.copyWith(
        isLoading: false,
        message: 'เกิดข้อผิดพลาดในการแปลที่อยู่: ${e.toString()}',
        address: 'Geocoding failed.',
      );
      print('Geocoding Error: $e');
    }
  }

  /// Main function to handle permissions and fetch location.
  Future<void> getCurrentLocation() async {
    // 1. Set Loading State and clear previous data
    state = state.copyWith(
      isLoading: true,
      message: 'กำลังตรวจสอบการอนุญาตตำแหน่ง...',
      address: null, // Clear old address
      position: null, // Clear old position
    );

    try {
      // 2. Check Service Status
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(isLoading: false, message: 'บริการตำแหน่งถูกปิดใช้งาน โปรดเปิด GPS.');
        return;
      }

      // 3. Check and Request Permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          state = state.copyWith(
            isLoading: false,
            message: 'การอนุญาตตำแหน่งถูกปฏิเสธอย่างถาวร ไม่สามารถดำเนินการต่อได้.',
          );
          return;
        }
      }

      // 4. Fetch Position
      state = state.copyWith(message: 'กำลังดึงพิกัดที่แม่นยำ...');

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      // 5. Success for Position, update state
      state = state.copyWith(position: position);

      // 6. Call geocoding function for Thai address
      await _getAddressFromPosition(position);
    } catch (e) {
      // 7. Error State (for initial location fetch)
      state = state.copyWith(isLoading: false, message: 'เกิดข้อผิดพลาดขณะดึงตำแหน่ง: ${e.toString()}');
      print('Location Fetch Error: $e');
    }
  }
}

// --- 3. STATE NOTIFIER PROVIDER ---

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) => LocationNotifier());

class GetAllDestination extends StateNotifier<AsyncValue<List<dynamic>>> {
  GetAllDestination(this.ref) : super(AsyncValue.loading());
  final Ref ref;

  Future<void> get() async {
    print('GetAllDestination');

    // try {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final localStorage = ref.watch(localStorageServiceProvider);
      final userData = localStorage.userData;
      print('userData');
      print(userData);
      if (userData.isNotEmpty) {
        Map<String, dynamic> header = {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userData['token']}',
        };
        final dio = Dio();
        String path = '${apiUrl}/api/get_all_jobs';
        // String path = '${apiUrl}/api/all_destination';
        print(path);
        final resApi = await dio.get(
          path,
          options: Options(headers: header, validateStatus: (_) => true),
        );
        print('all_destination----x');
        // print(resApi.data);
        // print(resApi.data);
        // print(resApi.statusCode);
        // print('all_destination----x1');
        if (resApi.statusCode == 200) {
          List<dynamic> listData = resApi.data;
          print(listData.length);
          // print(listData);
          print('all_destination----length');
          // Set<Marker> markers = <Marker>{};
          // List<Marker> listMarker = [];
          // final distanceLimit = ref.watch(distanceLimitProvider);
          // print('distanceLimit----x');
          // print(distanceLimit);
          // final getLocation = ref.watch(locationProvider);
          // print('getLocation');
          // print(jsonEncode(getLocation.position));
          // if (getLocation.position != null) {
          //   var icon = await CircleAvatar(
          //     backgroundColor: Colors.transparent,
          //     backgroundImage: AssetImage('assets/image/driving_pin.png'),
          //     radius: 20,
          //     // child: Icon(Icons.delivery_dining, color: Colors.white),
          //     // child: Icon(Icons.account_circle, color: xColors.color4),
          //   ).toBitmapDescriptor();
          //
          //   // final Marker newMarker = Marker(
          //   //   markerId: MarkerId('mLocation'),
          //   //   position: LatLng(getLocation.position!.latitude, getLocation.position!.longitude),
          //   //   icon: icon,
          //   //   infoWindow: InfoWindow(
          //   //     title: 'ตำแหน่งปัจจุบันของคุณ',
          //   //     snippet: '${getLocation.position!.latitude} , ${getLocation.position!.longitude}',
          //   //   ),
          //   // );
          //   // listMarker.add(newMarker);
          // }
          // print('jsonList'); jobDetail['status'] == 4
          listData = listData.where((x) => x['status'] != 4).toList();
          // listData = listData.where((x) => x['id'] == 169).toList();
          print('listData-------data');
          print(listData);
          print('listData-------data');
          for (int i = 0; i < listData.length; i++) {
            // final icon = await _createMarkerBitmap(listData[i]['id']);
            //  markers.add(
            //    Marker(
            //      markerId: MarkerId('m${listData[i]['id']}'),
            //      position: LatLng(listData[i]['latitude'], listData[i]['longitude']),
            //      // icon: icon,
            //      infoWindow: InfoWindow(title: listData[i]['device_id'], snippet: listData[i]['set_at']),
            //    ),
            //  );

            // final distance = Geolocator.distanceBetween(
            //   getLocation.position!.latitude,
            //   getLocation.position!.longitude,
            //   listData[i]['latitude'],
            //   listData[i]['longitude'],
            // );
            // final distanceKm = (distance / 1000);
            // // print('object-----------z');
            // // print(distanceKm);
            // listData[i]['distanceInMeters'] = distanceKm;
            //
            // if (0 <= distanceLimit) {
            //   var icon = await MarkerWidget(txt: listData[i]['id'].toString()).toBitmapDescriptor();
            //   // final Marker newMarker = Marker(
            //   //   markerId: MarkerId('m${listData[i]['id']}'),
            //   //   position: LatLng(listData[i]['latitude'], listData[i]['longitude']),
            //   //   icon: icon,
            //   //   infoWindow: InfoWindow(title: listData[i]['device_id'], snippet: listData[i]['set_at']),
            //   // );
            //   // listMarker.add(newMarker);
            //   var jobs_status = listData[i]['status'];
            //   var jobs_msg = 'Loading...';
            //   var btn_jobs = 'btn-outline-secondary';
            //   var btn_disable = 'disabled';
            //   var jobs_titles = 'งานใหม่';
            //
            //   if (jobs_status == 1) {
            //     jobs_titles = 'มีงานใหม่';
            //     jobs_msg = 'รับงาน';
            //     btn_jobs = ' btn-success';
            //     btn_disable = '';
            //   }
            //   if (jobs_status == 2) {
            //     jobs_titles = 'ดำเนินการ';
            //     jobs_msg = 'รับงานแล้ว';
            //     btn_jobs = ' btn-info';
            //     btn_disable = '';
            //   }
            //   if (jobs_status == 3) {
            //     jobs_titles = 'ไกล้เสร็จแล้ว';
            //     jobs_msg = 'กำลังส่ง';
            //     btn_jobs = ' btn-warning';
            //     btn_disable = '';
            //   }
            //   if (jobs_status == 4) {
            //     jobs_titles = 'ส่งแล้ว';
            //     jobs_msg = 'เสร็จแล้ว';
            //     btn_jobs = ' btn-danger';
            //     btn_disable = 'disabled';
            //   }
            //   listData[i]['jobs_titles'] = jobs_titles;
            //   listData[i]['jobs_msg'] = jobs_msg;
            // }
            var jobs_status = listData[i]['status'];
            var jobs_msg = 'Loading...';
            var btn_jobs = 'btn-outline-secondary';
            var btn_disable = 'disabled';
            var jobs_titles = 'งานใหม่';

            if (jobs_status == 1) {
              jobs_titles = 'มีงานใหม่';
              jobs_msg = 'รับงาน';
              btn_jobs = ' btn-success';
              btn_disable = '';
            }
            if (jobs_status == 2) {
              jobs_titles = 'ดำเนินการ';
              jobs_msg = 'รับงานแล้ว';
              btn_jobs = ' btn-info';
              btn_disable = '';
            }
            if (jobs_status == 3) {
              jobs_titles = 'ไกล้เสร็จแล้ว';
              jobs_msg = 'กำลังส่ง';
              btn_jobs = ' btn-warning';
              btn_disable = '';
            }
            if (jobs_status == 4) {
              jobs_titles = 'ส่งแล้ว';
              jobs_msg = 'เสร็จแล้ว';
              btn_jobs = ' btn-danger';
              btn_disable = 'disabled';
            }
            listData[i]['jobs_titles'] = jobs_titles;
            listData[i]['jobs_msg'] = jobs_msg;
          }
          // print('listData');
          // print(listData);
          // final List<dynamic> results = listData.map((x) async {
          //
          //   final icon = await _createMarkerBitmap(x['id']);
          //
          //   return  Marker(
          //     markerId: MarkerId('m${x['id']}'),
          //     position: LatLng(x['latitude'], x['longitude']),
          //     icon: icon,
          //     infoWindow: InfoWindow(title: x['device_id'], snippet: x['set_at']),
          //   );
          // }).toList();

          // print(listData);
          // ref.read(listMarkerProvider.notifier).state = listMarker;
          // print('markers-----sd');
          // print(listData);
          // Example of a full .when()

          // listData = listData.where((e) => e['distanceInMeters'] <= distanceLimit).toList();

          // if (listData.isNotEmpty) {
          //   // var list = await ref.watch(getAllDestinationProvider).value!;
          //
          //   print('listData-----x');
          //   ref.read(destinationProvider.notifier).state = listData[0];
          //   // ref.read(setPolyLineProvider.notifier).getData(_controller);
          // } else {
          //   print('listData-----xq');
          //   GoogleMapsNavigator.clearDestinations();
          //   // final polylinesNotifier = ref.read(polylinesProvider.notifier);
          //   //
          //   // polylinesNotifier.clearPolylines();
          //   // if (ref.watch(googleMapProvider) != null) {
          //   //   ref
          //   //       .read(googleMapProvider.notifier)
          //   //       .state!
          //   //       .animateCamera(
          //   //         CameraUpdate.newLatLngZoom(
          //   //           LatLng(getLocation.position!.latitude, getLocation.position!.longitude)!,
          //   //           15.0,
          //   //         ),
          //   //       );
          //   // }
          //
          //   print('listData-----x2q');
          // }
          print('listData-------dataX1');
          print(listData);
          return listData;
        } else {
          throw Exception('Failed to load locations from API');
        }
      } else {
        return [];
      }
    });
    // } catch (e) {
    //   if (kDebugMode) {
    //     print('error -> $e');
    //   }
    // }e
  }
}

final getAllDestinationProvider = StateNotifierProvider<GetAllDestination, AsyncValue<List<dynamic>>>((ref) {
  return GetAllDestination(ref);
});

double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  // Geolocator provides a convenient method
  return Geolocator.distanceBetween(lat1, lon1, lat2, lon2); // in meters
}

Future<BitmapDescriptor> _createMarkerBitmap(String text) async {
  const size = 100.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  // วาดวงกลมสีฟ้า
  canvas.drawCircle(Offset(size / 2, size / 2), size / 2, Paint()..color = Colors.blue);

  // วาดข้อความตรงกลาง
  final textPainter = TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  textPainter.paint(canvas, Offset(size / 2 - textPainter.width / 2, size / 2 - textPainter.height / 2));

  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

  return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
}

// final calculatedDistancesProvider = StreamProvider.autoDispose<List<dynamic>>((ref) {
//   // 1. Watch the stream of the user's live position
//   final userPositionAsync = ref.watch(locationStreamProvider);
//
//   // 2. Watch the list of target locations (Future is implicitly handled)
//   final targetsAsync = ref.watch(getAllDestinationProvider);
//   final distanceLimit = ref.watch(distanceLimitProvider);
//   print('distanceLimit----x');
//   print(distanceLimit);
//
//   if (userPositionAsync.hasValue && targetsAsync.hasValue) {
//     final userPosition = userPositionAsync.value!;
//     final targetLocations = targetsAsync.value!;
//     // The "loop" happens here using .map()
//     // print('object-----------d');
//     List<dynamic> results = targetLocations.map((x) {
//       // print(x['latitude']);
//       final distance = Geolocator.distanceBetween(
//         userPosition.latitude,
//         userPosition.longitude,
//         x['latitude'],
//         x['longitude'],
//       );
//       final distanceKm = (distance / 1000);
//       print('object-----------z');
//       print(distanceKm);
//       return {
//         'id': x['id'],
//         'device_id': x['device_id'],
//         'set_at': x['set_at'],
//         'started_at': x['started_at'],
//         'latitude': x['latitude'],
//         'longitude': x['longitude'],
//         'status': x['status'],
//         'distanceInMeters': distanceKm,
//       };
//     }).toList();
//     print('results');
//     print(results);
//     results = results.where((e) => e['distanceInMeters'] <= 5).toList();
//     print('results-----s');
//     print(results);
//     // Since this is a StreamProvider, we *yield* the updated list.
//     // The UI will update every time the userPositionStreamProvider yields a new value.
//     return Stream.value(results);
//   } else if (targetsAsync.isLoading || userPositionAsync.isLoading) {
//     // Return an empty list or a loading placeholder stream
//     return Stream.value([]);
//   }
//
//   // Handle error cases or permission issues
//   return Stream.error('Error fetching data or location.');
// });

// class MapNotifier extends StateNotifier<MapState> {
//   MapNotifier() : super(MapState(polylines: <Polyline>{}));
//
//   void addPolyline(Polyline polyline) {
//     state = state.copyWith(polylines: {...state.polylines, polyline});
//   }
//
//   void clearPolylines() {
//     state = state.copyWith(polylines: {});
//   }
// }

// final polylinesProvider = StateNotifierProvider<MapNotifier, MapState>((ref) => MapNotifier());

class SetPolyLineNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    // Initial state: Idle/Ready (data(null))
    return const AsyncValue.data(null);
  }

  // 2. The async method that performs the side effect
  Future<void> getData(GoogleNavigationViewController? _controller) async {
    // Set state to loading
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(() async {
      // final userPositionAsync = ref.watch(locationProvider);
      var _destination = ref.watch(destinationProvider);
      // LatLng _destination = LatLng(destination['latitude'], destination['longitude']);
      // LatLng _currentLocation = LatLng(userPositionAsync.position!.latitude, userPositionAsync.position!.longitude);
      // final points = await getRoutePoints(_currentLocation, _destination);
      //
      // if (points.isNotEmpty) {
      //   final bounds = _boundsFromLatLngList(points);
      //
      //   final polylinesNotifier = ref.read(polylinesProvider.notifier);
      //   polylinesNotifier.clearPolylines();
      //   polylinesNotifier.addPolyline(
      //     Polyline(polylineId: const PolylineId('route'), points: points, color: Colors.orange, width: 5),
      //   );
      //
      //   ref.read(googleMapProvider.notifier).state?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      // }
      print('SetPolyLineNotifier=-------sd');
      print(_destination['latitude']);
      // print(_destination);
      print(_destination);
      final destination = Destinations(
        waypoints: [
          NavigationWaypoint.withLatLngTarget(
            title: _destination['id'].toString(),
            target: LatLng(latitude: _destination['latitude'], longitude: _destination['longitude']),
          ),
        ],
        displayOptions: NavigationDisplayOptions(
          showDestinationMarkers: true,
          showTrafficLights: true,
          showStopSigns: true,
        ),
        routingOptions: RoutingOptions(
          travelMode: NavigationTravelMode.driving,
          // avoidHighways: true,
          // avoidTolls: true,
          // avoidFerries: true,
        ),
      );
      // var location = await _controller!.getMyLocation();

      // List<MarkerOptions> x = [
      //   MarkerOptions(
      //     position: LatLng(latitude: _destination['latitude'], longitude: _destination['longitude']),
      //     infoWindow: InfoWindow(title: "จุดหมาย", snippet: "กรุงเทพมหานคร"),
      //     alpha: 1.0, // ความโปร่งใส (0.0 - 1.0)
      //     icon: ImageDescriptor(registeredImageId: 'ddd'),
      //   ),
      // ];
      // await _controller?.addMarkers(x);
      await GoogleMapsNavigator.setDestinations(destination);
      await _controller?.showRouteOverview();
      await _controller?.setPadding(EdgeInsets.all(10));
    });

    state = result;

    if (state.hasError) {
      state = const AsyncValue.data(null);
    }
  }
}

// 3. The Provider
final setPolyLineProvider = NotifierProvider<SetPolyLineNotifier, AsyncValue<void>>(SetPolyLineNotifier.new);

// Future<List<LatLng>> getRoutePoints(LatLng origin, LatLng destination) async {
//   final apiKey = 'AIzaSyDHHnoFgRbZzudVXem5OKNRVxxKAmHEmlE';
//   final url =
//       'https://maps.googleapis.com/maps/api/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=$apiKey';
//   final dio = Dio();
//   final response = await dio.get(url);
//   print(response);
//   if (response.statusCode == 200) {
//     final Map<String, dynamic> data = response.data;
//     if ((data['routes'] as List).isNotEmpty) {
//       final encodedPolyline = data['routes'][0]['overview_polyline']['points'];
//       return decodePolyline(encodedPolyline);
//     }
//   }
//   return [];
// }

// List<LatLng> decodePolyline(String encoded) {
//   List<LatLng> poly = [];
//   int index = 0, len = encoded.length;
//   int lat = 0, lng = 0;
//
//   while (index < len) {
//     int b, shift = 0, result = 0;
//     do {
//       b = encoded.codeUnitAt(index++) - 63;
//       result |= (b & 0x1f) << shift;
//       shift += 5;
//     } while (b >= 0x20);
//     int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
//     lat += dlat;
//
//     shift = 0;
//     result = 0;
//     do {
//       b = encoded.codeUnitAt(index++) - 63;
//       result |= (b & 0x1f) << shift;
//       shift += 5;
//     } while (b >= 0x20);
//     int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
//     lng += dlng;
//
//     poly.add(LatLng(lat / 1E5, lng / 1E5));
//   }
//   return poly;
// }
//
// LatLngBounds _boundsFromLatLngList(List<LatLng> points) {
//   double minLat = points.first.latitude;
//   double maxLat = points.first.latitude;
//   double minLng = points.first.longitude;
//   double maxLng = points.first.longitude;
//
//   for (final p in points) {
//     if (p.latitude < minLat) minLat = p.latitude;
//     if (p.latitude > maxLat) maxLat = p.latitude;
//     if (p.longitude < minLng) minLng = p.longitude;
//     if (p.longitude > maxLng) maxLng = p.longitude;
//   }
//
//   return LatLngBounds(southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng));
// }

// class MapState {
//   final Set<Polyline> polylines;
//
//   const MapState({required this.polylines});
//
//   // Method for immutable updates
//   MapState copyWith({Set<Polyline>? polylines}) {
//     return MapState(polylines: polylines ?? this.polylines);
//   }
// }

class MarkerWidget extends ConsumerWidget {
  String txt;

  MarkerWidget({this.txt = '', super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CircleAvatar(
      backgroundColor: ColorsX.color1,
      // backgroundImage: AssetImage('assets/image/logo.jpg'),
      radius: 20,
      child: Text(
        txt,
        style: Theme.of(
          context,
        ).textTheme.titleMedium!.copyWith(color: Colors.white, fontWeight: FontWeight.bold, height: 1),
      ),
      // child: Icon(Icons.account_circle, color: xColors.color4),
    );
  }
}

class AcceptJobNotifier extends StateNotifier<AsyncValue<bool>> {
  AcceptJobNotifier(this.ref) : super(AsyncData(false));
  final Ref ref;

  Future<bool> AcceptJob(String device_id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async {
        final localStorage = ref.watch(localStorageServiceProvider);
        final userData = localStorage.userData;
        if (userData.isNotEmpty) {
          Map<String, dynamic> header = {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${userData['token']}',
          };
          print(device_id);
          final dio = Dio();
          String path = '${apiUrl}/api/accept_job?device_id=${device_id}';
          print(path);
          //
          // print(header);

          final resApi = await dio.post(
            path,

            // data: {'device_id': device_id},
            options: Options(headers: header, validateStatus: (_) => true),
          );
          print(resApi);
          // print(resApi.data['status']);
          // print(resApi.data['data']);
          print(resApi.statusCode);
          if (resApi.statusCode == 200) {
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      },

      // else{
      //   return false;
      // }
    );
    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }

  Future<bool> updateLocation() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async {
        try {
          final localStorage = ref.watch(localStorageServiceProvider);
          final userData = localStorage.userData;
          if (userData.isNotEmpty) {
            Map<String, dynamic> header = {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${userData['token']}',
            };
            final dio = Dio();
            String path = '${apiUrl}/api/driver/update_location';
            print(path);
            //
            // print(header);
            final userPositionAsync = ref.watch(locationProvider);
            var destination = ref.watch(destinationProvider);

            LatLng _currentLocation = LatLng(
              latitude: userPositionAsync.position!.latitude,
              longitude: userPositionAsync.position!.longitude,
            );
            final resApi = await dio.post(
              path,
              data: {'latitude': _currentLocation.latitude, 'longitude': _currentLocation.longitude},

              options: Options(headers: header, validateStatus: (_) => true),
            );
            print(resApi);
            // print(resApi.data['status']);
            // print(resApi.data['data']);
            print(resApi.statusCode);
            if (resApi.statusCode == 200) {
              return true;
            } else {
              return false;
            }
          } else {
            return false;
          }
        } catch (e, s) {
          // print('error : $e');
          state = AsyncValue.error(e, s);
          rethrow;
        }
      },

      // else{
      //   return false;
      // }
    );
    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }

  Future<bool> sendFcmNotify(String customer_id, String title, String body) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async {
        final localStorage = ref.watch(localStorageServiceProvider);
        final userData = localStorage.userData;
        if (userData.isNotEmpty) {
          Map<String, dynamic> header = {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${userData['token']}',
          };
          final PackageInfo packageInfo = await PackageInfo.fromPlatform();
          print(customer_id);
          print('sendFcmNotify');
          final dio = Dio();
          String path = 'https://fcm.washlover.com/api/registers?customer_id=${customer_id}';
          print(path);
          //
          // print(header);
          final resApi = await dio.get(
            path,
            // data: {'device_id': device_id},
            options: Options(headers: header, validateStatus: (_) => true),
          );
          print(resApi.data);
          // print(resApi.data['status']);
          // print(resApi.data['data']);
          print(resApi.statusCode);
          if (resApi.statusCode == 200) {
            List<dynamic> listData = resApi.data['data'];
            if (listData.isNotEmpty) {
              for (var x in listData) {
                print(x);
                print(x['token']);
                print(x['customer_id']);

                var dataJson = {
                  'customer_id': x['customer_id'],
                  'title': '📢 ${title}',
                  'body': body,
                  'project': 'washlover',
                };
                String path = 'https://fcm.washlover.com/api/send-to-user';
                print(path);
                final resApi = await dio.post(
                  path,
                  data: dataJson,
                  options: Options(validateStatus: (_) => true),
                );
                print('resApi-------send');
                print(resApi);

                print(resApi.statusCode);
                Map<String, dynamic> res = Map<String, dynamic>();
                if (resApi.statusCode == 200) {
                  return true;
                } else {
                  return false;
                }
              }
            }
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      },

      // else{
      //   return false;
      // }
    );
    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }
}

final acceptJobController = StateNotifierProvider<AcceptJobNotifier, AsyncValue<bool>>((ref) => AcceptJobNotifier(ref));

class EndJobNotifier extends StateNotifier<AsyncValue<bool>> {
  EndJobNotifier(this.ref) : super(AsyncData(false));
  final Ref ref;

  Future<bool> endJob(String device_id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async {
        final localStorage = ref.watch(localStorageServiceProvider);
        final userData = localStorage.userData;
        if (userData.isNotEmpty) {
          Map<String, dynamic> header = {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${userData['token']}',
          };

          final dio = Dio();
          String path = '${apiUrl}/api/update_status';
          print(path);
          //
          // print(header);

          final resApi = await dio.post(
            path,

            data: {'device_id': device_id, 'new_status': 4},
            options: Options(headers: header, validateStatus: (_) => true),
          );
          print(resApi);
          // print(resApi.data['status']);
          // print(resApi.data['data']);
          print(resApi.statusCode);
          if (resApi.statusCode == 200) {
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      },

      // else{
      //   return false;
      // }
    );
    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }

  Future<bool> saveLocation(String device_id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async {
        final localStorage = ref.watch(localStorageServiceProvider);
        final userData = localStorage.userData;
        if (userData.isNotEmpty) {
          Map<String, dynamic> header = {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${userData['token']}',
          };
          final dio = Dio();
          String path = '${apiUrl}/api/save_location';
          print(path);
          //
          // print(header);
          final userPositionAsync = ref.watch(locationProvider);
          var destination = ref.watch(destinationProvider);

          LatLng _currentLocation = LatLng(
            latitude: userPositionAsync.position!.latitude,
            longitude: userPositionAsync.position!.longitude,
          );
          final resApi = await dio.post(
            path,
            data: {
              'device_id': device_id,
              'job_id': device_id,
              'latitude': _currentLocation.latitude,
              'longitude': _currentLocation.longitude,
              'speed': userPositionAsync.position!.speed,
              'accuracy': userPositionAsync.position!.accuracy,
              'timestamp': DateTime.now().toIso8601String(),
            },

            options: Options(headers: header, validateStatus: (_) => true),
          );
          print(resApi);
          // print(resApi.data['status']);
          // print(resApi.data['data']);
          print(resApi.statusCode);
          if (resApi.statusCode == 200) {
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      },

      // else{
      //   return false;
      // }
    );
    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }
}

final endJobController = StateNotifierProvider<EndJobNotifier, AsyncValue<bool>>((ref) => EndJobNotifier(ref));

class SendNotifyNotifier extends StateNotifier<AsyncValue<bool>> {
  SendNotifyNotifier(this.ref) : super(AsyncData(false));
  final Ref ref;

  Future<bool> sendNotify(String token) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final localStorage = ref.watch(localStorageServiceProvider);
      final userData = localStorage.userData;
      if (userData.isNotEmpty) {
        final Dio dio = Dio();
        Map<String, dynamic> header = {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userData['token']}',
        };
        final Map<String, dynamic> data = {
          "token": token,
          "title": "แจ้งเตือน API ใหม่!",
          "body": "ระบบได้ส่งข้อความผ่าน API",
          "data": {"screen": "/History", "product_id": "P12345"},
        };
        String path = 'http://192.168.1.183:3000/send-fcm-driver';
        print(path);
        print(token);
        final response = await dio.post(
          path,
          data: data,
          options: Options(headers: header, validateStatus: (_) => true),
        );
        if (response.statusCode == 200 && response.data['success'] == true) {
          print("✅ ส่งข้อความ FCM สำเร็จจาก Flutter.");
          return true;
        } else {
          print("❌ ส่งข้อความ FCM ล้มเหลว. Server Response: ${response.data}");
          return false;
        }
        // Map<String, dynamic> header = {
        //   'Content-Type': 'application/json',
        //   'Authorization': 'Bearer ${userData['token']}',
        // };

        //
        // print(header);

        // final resApi = await dio.post(
        //   path,
        //
        //   data: {
        //     "token": token,
        //     "title": "แจ้งเตือน API ใหม่!",
        //     "body": "ระบบได้ส่งข้อความผ่าน Express.js API",
        //     "data": {"screen": "product_details", "product_id": "P12345"},
        //   },
        //   options: Options(headers: header, validateStatus: (_) => true),
        // );
        // print(resApi);
        // // print(resApi.data['status']);
        // // print(resApi.data['data']);
        // print(resApi.statusCode);
        // if (resApi.statusCode == 200) {
        //   return true;
        // } else {
        //   return false;
        // }
      } else {
        return false;
      }
    });
    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }
}

final sendNotifyController = StateNotifierProvider<SendNotifyNotifier, AsyncValue<bool>>(
  (ref) => SendNotifyNotifier(ref),
);

class MapLauncherNotifier extends Notifier<void> {
  @override
  void build() {
    // No state to manage here, so the build method is simple.
    return;
  }

  /// Constructs the Google Maps URL and launches the external app.
  /// Omitting the source (saddr) tells Google Maps to use the device's current location.
  Future<void> launchGoogleMapsNavigator({required double destinationLat, required double destinationLng}) async {
    // The native Google Maps navigation URL
    final uri = Uri.parse('google.navigation:q=$destinationLat,$destinationLng&mode=d');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // Fallback: If Google Maps app is not installed, open in browser.
      final webUri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$destinationLat,$destinationLng');
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } else {
        // Handle the error gracefully, e.g., show a snackbar.
        print('Could not launch Google Maps for navigation.');
        // Consider throwing an exception or showing a user-friendly error message.
        // throw 'Could not launch $uri';
      }
    }
  }

  Future<void> launchGoogleMapsOrAppStore() async {
    final Uri googleMapsUri = Uri.parse('comgooglemaps://');
    final Uri appStoreUri = Uri.parse(
      'https://apps.apple.com/us/app/google-maps-transit-food/id585027354',
    ); // Replace with the correct App Store URL for your region if needed

    if (await canLaunchUrl(googleMapsUri)) {
      // Google Maps is installed, launch it
      await launchUrl(googleMapsUri);
    } else {
      // Google Maps is not installed, open App Store
      if (await canLaunchUrl(appStoreUri)) {
        await launchUrl(appStoreUri, mode: LaunchMode.externalApplication);
      } else {
        // Handle case where App Store link cannot be opened (unlikely)
        print('Could not open App Store.');
      }
    }
  }
}

// 2. Define the Provider
final mapLauncherProvider = NotifierProvider<MapLauncherNotifier, void>(MapLauncherNotifier.new);
final sheetSizeProvider = StateProvider<double>((ref) => 0.2);

final draggableSheetControllerProvider = Provider<DraggableScrollableController>((ref) {
  final controller = DraggableScrollableController();

  // Clean up the controller when the provider is disposed (no longer watched).
  ref.onDispose(() => controller.dispose());

  // Add listener when the controller is first created/read
  WidgetsBinding.instance.addPostFrameCallback((_) {
    // Add a listener to update the sheetSizeProvider whenever the size changes.
    controller.addListener(() {
      // Use ref.read to set the state, avoiding rebuilding the whole widget tree

      ref.read(sheetSizeProvider.notifier).state = controller.size;
    });
  });

  return controller;
});
final isNavigatorSizeProvider = StateProvider<double>((ref) => 0.2);
