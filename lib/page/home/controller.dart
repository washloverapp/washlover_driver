import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:washlover_driver/service/apiUrl.dart';
import 'package:washlover_driver/service/local_storage.dart';
import 'package:washlover_driver/theme/custom_themes.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

final isOnlineProvider = StateProvider<bool>((ref) => false);
final userLocationProvider = StateProvider<LatLng?>((ref) => null);
final listAllDestinationProvider = StateProvider<List<dynamic>>((ref) => []);
final listMarkerProvider = StateProvider<List<Marker>>((ref) => []);
// final polylinesProvider = StateProvider<Set<Polyline>>((ref) => {});
final googleMapProvider = StateProvider<GoogleMapController?>((ref) => null);
final destinationProvider = StateProvider<Map<String, dynamic>>((ref) => <String, dynamic>{});
final jobDetailProvider = StateProvider<Map<String, dynamic>>((ref) => <String, dynamic>{});

const LocationSettings locationSettings = LocationSettings(
  accuracy: LocationAccuracy.bestForNavigation,
  distanceFilter: 10, // Update every 10 meters
);

final locationStreamProvider = StreamProvider.autoDispose<Position>((ref) async* {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw 'Location services are disabled.';
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw 'Location permissions are denied.';
    }
  }

  // Use yield* to forward the entire stream from geolocator
  yield* Geolocator.getPositionStream(locationSettings: locationSettings);
});

class GetLocationNotifier extends StateNotifier<AsyncValue<Position>> {
  GetLocationNotifier(this.ref) : super(AsyncValue.loading());
  final Ref ref;
  void get() async {
    print('GetLocationNotifier');

    try {
      state = const AsyncValue.loading();

      state = await AsyncValue.guard(() async {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          throw 'Location services are disabled.';
        }

        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied ||
              permission == LocationPermission.deniedForever) {
            throw 'Location permissions are denied.';
          }
        }
        Position current = await Geolocator.getCurrentPosition(locationSettings: locationSettings);
        print(current);
        return current;
      });
    } catch (e) {
      if (kDebugMode) {
        print('error -> $e');
      }
    }
  }
}

final getLocationProvider = StateNotifierProvider<GetLocationNotifier, AsyncValue<Position>>((ref) {
  return GetLocationNotifier(ref);
});

class GetAllDestination extends StateNotifier<AsyncValue<List<dynamic>>> {
  GetAllDestination(this.ref) : super(AsyncValue.loading());
  final Ref ref;
  void get() async {
    print('GetAllDestination');

    try {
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
          String path = '${apiUrl}/api/all_destination';
          print(path);
          final resApi = await dio.get(
            path,
            options: Options(headers: header, validateStatus: (_) => true),
          );
          print('all_destination----x');
          print(resApi);
          // print(resApi.data);
          // print(resApi.statusCode);

          if (resApi.statusCode == 200) {
            List<dynamic> listData = resApi.data;
            Set<Marker> markers = <Marker>{};
            List<Marker> listMarker = [];
            final getLocation = ref.watch(getLocationProvider);
            if (getLocation.hasValue) {
              var icon = await CircleAvatar(
                backgroundColor: Colors.transparent,
                backgroundImage: AssetImage('assets/image/driving_pin.png'),
                radius: 20,
                // child: Icon(Icons.delivery_dining, color: Colors.white),
                // child: Icon(Icons.account_circle, color: xColors.color4),
              ).toBitmapDescriptor();

              final Marker newMarker = Marker(
                markerId: MarkerId('mLocation'),
                position: LatLng(getLocation.value!.latitude, getLocation.value!.longitude),
                icon: icon,
                infoWindow: InfoWindow(
                  title: 'ตำแหน่งปัจจุบันของคุณ',
                  snippet: '${getLocation.value!.latitude} , ${getLocation.value!.longitude}',
                ),
              );
              listMarker.add(newMarker);
            }
            // print('jsonList');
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
              var icon = await MarkerWidget(txt: listData[i]['id'].toString()).toBitmapDescriptor();
              final Marker newMarker = Marker(
                markerId: MarkerId('m${listData[i]['id']}'),
                position: LatLng(listData[i]['latitude'], listData[i]['longitude']),
                icon: icon,
                infoWindow: InfoWindow(
                  title: listData[i]['device_id'],
                  snippet: listData[i]['set_at'],
                ),
              );
              listMarker.add(newMarker);
            }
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
            print('markers-----sd');
            print(listData);
            ref.read(listMarkerProvider.notifier).state = listMarker;
            return listData;
          } else {
            throw Exception('Failed to load locations from API');
          }
        } else {
          return [];
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('error -> $e');
      }
    }
  }
}

final getAllDestinationProvider =
    StateNotifierProvider<GetAllDestination, AsyncValue<List<dynamic>>>((ref) {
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

  textPainter.paint(
    canvas,
    Offset(size / 2 - textPainter.width / 2, size / 2 - textPainter.height / 2),
  );

  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

  return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
}

final calculatedDistancesProvider = StreamProvider.autoDispose<List<dynamic>>((ref) {
  // 1. Watch the stream of the user's live position
  final userPositionAsync = ref.watch(locationStreamProvider);

  // 2. Watch the list of target locations (Future is implicitly handled)
  final targetsAsync = ref.watch(getAllDestinationProvider);

  if (userPositionAsync.hasValue && targetsAsync.hasValue) {
    final userPosition = userPositionAsync.value!;
    final targetLocations = targetsAsync.value!;

    // The "loop" happens here using .map()
    // print('object-----------d');
    final List<dynamic> results = targetLocations.map((x) {
      // print(x['latitude']);
      final distance = Geolocator.distanceBetween(
        userPosition.latitude,
        userPosition.longitude,
        x['latitude'],
        x['longitude'],
      );
      // print('object-----------z');
      // print(distance);
      return {
        'id': x['id'],
        'device_id': x['device_id'],
        'set_at': x['set_at'],
        'started_at': x['started_at'],
        'latitude': x['latitude'],
        'longitude': x['longitude'],
        'status': x['status'],
        'distanceInMeters': distance,
      };
    }).toList();

    // Since this is a StreamProvider, we *yield* the updated list.
    // The UI will update every time the userPositionStreamProvider yields a new value.
    return Stream.value(results);
  } else if (targetsAsync.isLoading || userPositionAsync.isLoading) {
    // Return an empty list or a loading placeholder stream
    return Stream.value([]);
  }

  // Handle error cases or permission issues
  return Stream.error('Error fetching data or location.');
});

class MapNotifier extends StateNotifier<MapState> {
  MapNotifier() : super(MapState(polylines: <Polyline>{}));

  void addPolyline(Polyline polyline) {
    state = state.copyWith(polylines: {...state.polylines, polyline});
  }

  void clearPolylines() {
    state = state.copyWith(polylines: {});
  }
}

final polylinesProvider = StateNotifierProvider<MapNotifier, MapState>((ref) => MapNotifier());

class SetPolyLineNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    // Initial state: Idle/Ready (data(null))
    return const AsyncValue.data(null);
  }

  // 2. The async method that performs the side effect
  Future<void> getData() async {
    // Set state to loading
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(() async {
      final userPositionAsync = ref.watch(locationStreamProvider);
      var destination = ref.watch(destinationProvider);
      LatLng _destination = LatLng(destination['latitude'], destination['longitude']);
      LatLng _currentLocation = LatLng(
        userPositionAsync.value!.latitude,
        userPositionAsync.value!.longitude,
      );
      final points = await getRoutePoints(_currentLocation, _destination);

      print('points----x2');
      print(points);
      print('points----x2-z');
      if (points.isNotEmpty) {
        final bounds = _boundsFromLatLngList(points);

        final polylinesNotifier = ref.read(polylinesProvider.notifier);
        polylinesNotifier.clearPolylines();
        polylinesNotifier.addPolyline(
          Polyline(
            polylineId: const PolylineId('route'),
            points: points,
            color: Colors.orange,
            width: 5,
          ),
        );

        ref
            .read(googleMapProvider.notifier)
            .state
            ?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
      }
    });

    state = result;

    if (state.hasError) {
      state = const AsyncValue.data(null);
    }
  }
}

// 3. The Provider
final setPolyLineProvider = NotifierProvider<SetPolyLineNotifier, AsyncValue<void>>(
  SetPolyLineNotifier.new,
);

Future<List<LatLng>> getRoutePoints(LatLng origin, LatLng destination) async {
  final apiKey = 'AIzaSyBF058dNvS_jaxJRp_buRM5DoPaVojsmEs';
  final url =
      'https://maps.googleapis.com/maps/api/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=$apiKey';
  final dio = Dio();
  final response = await dio.get(url);
  if (response.statusCode == 200) {
    final Map<String, dynamic> data = response.data;
    if ((data['routes'] as List).isNotEmpty) {
      final encodedPolyline = data['routes'][0]['overview_polyline']['points'];
      return decodePolyline(encodedPolyline);
    }
  }
  return [];
}

List<LatLng> decodePolyline(String encoded) {
  List<LatLng> poly = [];
  int index = 0, len = encoded.length;
  int lat = 0, lng = 0;

  while (index < len) {
    int b, shift = 0, result = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
    lat += dlat;

    shift = 0;
    result = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
    lng += dlng;

    poly.add(LatLng(lat / 1E5, lng / 1E5));
  }
  return poly;
}

LatLngBounds _boundsFromLatLngList(List<LatLng> points) {
  double minLat = points.first.latitude;
  double maxLat = points.first.latitude;
  double minLng = points.first.longitude;
  double maxLng = points.first.longitude;

  for (final p in points) {
    if (p.latitude < minLat) minLat = p.latitude;
    if (p.latitude > maxLat) maxLat = p.latitude;
    if (p.longitude < minLng) minLng = p.longitude;
    if (p.longitude > maxLng) maxLng = p.longitude;
  }

  return LatLngBounds(southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng));
}

class MapState {
  final Set<Polyline> polylines;

  const MapState({required this.polylines});

  // Method for immutable updates
  MapState copyWith({Set<Polyline>? polylines}) {
    return MapState(polylines: polylines ?? this.polylines);
  }
}

class MarkerWidget extends ConsumerWidget {
  String txt;
  MarkerWidget({this.txt = '', super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CircleAvatar(
      backgroundColor: xColors.color1,
      // backgroundImage: AssetImage('assets/image/logo.jpg'),
      radius: 20,
      child: Text(
        txt,
        style: Theme.of(context).textTheme.titleMedium!.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          height: 1,
        ),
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
          final userPositionAsync = ref.watch(locationStreamProvider);
          var destination = ref.watch(destinationProvider);

          LatLng _currentLocation = LatLng(
            userPositionAsync.value!.latitude,
            userPositionAsync.value!.longitude,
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

final acceptJobController = StateNotifierProvider<AcceptJobNotifier, AsyncValue<bool>>(
  (ref) => AcceptJobNotifier(ref),
);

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
