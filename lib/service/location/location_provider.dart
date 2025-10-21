import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:location_platform_interface/location_platform_interface.dart';
import 'package:washlover_driver/page/map/controller.dart';

final currentLocationProvider = StateProvider<LatLng>((ref) => LatLng(0,0));

final locationProvider = StateNotifierProvider<LocationNotifier, LatLng?>((ref) {
  return LocationNotifier(ref);
});

class LocationNotifier extends StateNotifier<LatLng?> {
  LocationNotifier(this.ref) : super(null);
  final Ref ref;
  final Location _location = Location();
  StreamSubscription<LocationData>? _locationSubscription;
  Future<void> initializeLocation() async {

    ref.read(closeMapProvider.notifier).state = false;
    final hasPermission = await _requestLocationPermission();
    if (hasPermission) {
      _locationSubscription = _location.onLocationChanged.listen((LocationData locationData)  {
        if (mounted) {
          if (ref.read(closeMapProvider)) {
            return;
          } else {
            if (locationData.latitude != null && locationData.longitude != null) {
              print('object-------SS');
              state = LatLng(locationData.latitude!, locationData.longitude!);
              ref.read(currentLocationProvider.notifier).state = state!;

              // process();




            }

            // _checkLocation(state!);
          }
        }

      });
    }
    // state ??= const LatLng(16.451599, 102.784853);
  }
  Future<void> process() async {
    final listLat = ref.watch(listLocationProvider);
    List<dynamic> listLocation = [];
    for(int i = 0; i < listLat.length;i++){
      var Distance = await calculateDistanceInMeters(state!.latitude,state!.longitude,listLat[i]['latitude'],listLat[i]['longitude']);
      print(Distance);
      // listLocation.add(
      //     {
      //       'name': 'Wash Lover ${i+1}',
      //       'distance': Distance,
      //       'latitude': listLat[i].latitude,
      //       'longitude': listLat[i].longitude,
      //     });
      listLat[i]['distance'] = Distance;
    }
  }
  void stopLocationTracking() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    if (kDebugMode) {
      print('Location tracking stopped.');
    }
  }

  Future<bool> _requestLocationPermission() async {
    final permissionStatus = await _location.requestPermission();
    return permissionStatus == PermissionStatus.granted;
  }

  // void _checkLocation(LatLng currentLocation) {
  //   final polygons = ref.read(polygonProvider).value;
  //   if (polygons == null) return;
  //
  //   // สมมติว่าใช้ Polygon เดียว
  //   final polygon = polygons;
  //   final polygonPoints = polygon.points;
  //
  //   final isInside = _isPointInPolygon(currentLocation, polygonPoints);
  //   if (!isInside) {
  //     ref.read(isInOfAreaProvider.notifier).state = false;
  //     // if (kDebugMode) {
  //     //   print('อยู่นอกเขตพื้นที่');
  //     // }
  //   } else {
  //     ref.read(isInOfAreaProvider.notifier).state = true;
  //     // if (kDebugMode) {
  //     //   print('อยู่ในเขตพื้นที่');
  //     // }
  //   }
  // }

  bool _isPointInPolygon(LatLng point, List<LatLng> polygonPoints) {
    int intersections = 0;
    for (int i = 0; i < polygonPoints.length - 1; i++) {
      LatLng p1 = polygonPoints[i];
      LatLng p2 = polygonPoints[i + 1];

      if (_rayIntersectsSegment(point, p1, p2)) {
        intersections++;
      }
    }
    return intersections % 2 != 0;
  }

  bool _rayIntersectsSegment(LatLng point, LatLng p1, LatLng p2) {
    double px = point.latitude;
    double py = point.longitude;
    double p1x = p1.latitude;
    double p1y = p1.longitude;
    double p2x = p2.latitude;
    double p2y = p2.longitude;

    if (p1y > p2y) {
      LatLng temp = p1;
      p1 = p2;
      p2 = temp;
    }

    if (py == p1y || py == p2y) {
      py += 0.0000001;
    }

    if (py < p1y || py > p2y || px > p1x && px > p2x) {
      return false;
    }

    if (px < p1x && px < p2x) {
      return true;
    }

    double xinters = (py - p1y) * (p2x - p1x) / (p2y - p1y) + p1x;
    return px <= xinters;
  }
}

final closeMapProvider = StateProvider<bool>((ref) => false);
