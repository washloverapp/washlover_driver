import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_navigation_flutter/google_navigation_flutter.dart';

import 'controller.dart';

class NavigationPage extends ConsumerStatefulWidget {
  @override
  ConsumerState createState() => _NavigationPageState();
}

class _NavigationPageState extends ConsumerState<NavigationPage> {
  GoogleNavigationViewController? _controller;
  bool _isNavigating = false;

  void _listenToEvents() {
    // เหตุการณ์เมื่อผู้ใช้เบี่ยงออกจากเส้นทาง
    GoogleMapsNavigator.setOnReroutingListener(() {
      print('กำลังคำนวณเส้นทางใหม่...');
    });

    // เหตุการณ์เมื่อถึงจุดหมาย
    GoogleMapsNavigator.setOnArrivalListener((event) {
      print('setOnArrivalListener');
      print('ถึงจุดหมาย');
      print(event.waypoint.title);
      GoogleMapsNavigator.stopGuidance();
      GoogleMapsNavigator.simulator.pauseSimulation();
      setState(() => _isNavigating = false);
    });

    // เหตุการณ์ข้อมูลการนำทางแบบเรียลไทม์ (ระยะทาง, คำแนะนำ)
    GoogleMapsNavigator.setNavInfoListener((info) {
      print('setNavInfoListener');
      print(info.navInfo.distanceToCurrentStepMeters);
    });
  }

  @override
  void initState() {
    super.initState();
    _initializeNavigation();
    _listenToEvents();
  }

  // 1. Initialize SDK
  Future _initializeNavigation() async {
    if (!await GoogleMapsNavigator.areTermsAccepted()) {
      await GoogleMapsNavigator.showTermsAndConditionsDialog('ยืนยันการใช้งาน', 'Washlover Driver');
    }
    // ตรวจสอบสิทธิ์ Location ก่อนเสมอ (ใช้ permission_handler)
    // await Permission.location.request();

    // ตั้งค่า Session
    await GoogleMapsNavigator.initializeNavigationSession(taskRemovedBehavior: TaskRemovedBehavior.continueService);
  }

  @override
  void dispose() {
    if (_isNavigating) {
      GoogleMapsNavigator.cleanup();
    }
    GoogleMapsNavigator.clearDestinations();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationProvider);
    return Scaffold(
      appBar: AppBar(title: Text("Google Nav Demo")),
      body: Stack(
        children: [
          // 2. Navigation View Widget
          GoogleMapsNavigationView(
            onViewCreated: (GoogleNavigationViewController controller) {
              _controller = controller;
              _controller?.setMyLocationEnabled(true);
              _controller?.setNavigationHeaderEnabled(true);
              // _controller?.setNavigationUIEnabled(true);
              // _controller?.isRecenterButtonEnabled();
              _controller?.isNavigationUIEnabled();
              _controller?.followMyLocation(CameraPerspective.topDownHeadingUp, zoomLevel: 17);
              _controller?.setRecenterButtonEnabled(true);
              _controller?.settings.setMapToolbarEnabled(true);
            },
            initialNavigationUIEnabledPreference: NavigationUIEnabledPreference.disabled,
            // initialRotateGesturesEnabled: true,
            // initialCompassEnabled: true,
            // initialScrollGesturesEnabled: true,
            initialMapType: MapType.satellite,
            initialMapToolbarEnabled: true,
            initialScrollGesturesEnabledDuringRotateOrZoom: true,
            initialCameraPosition: CameraPosition(
              target: LatLng(latitude: location.position!.latitude, longitude: location.position!.longitude),
              zoom: 17,
            ),
            // initialZoomGesturesEnabled: true,
            // initialZoomControlsEnabled: true,
            initialTiltGesturesEnabled: true,
          ),

          // ปุ่มควบคุม
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Column(
              children: [
                ElevatedButton.icon(
                  icon: Icon(_isNavigating ? Icons.stop : Icons.directions),
                  label: Text(_isNavigating ? "Stop Navigation" : "Start Navigation"),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: _isNavigating ? Colors.red : Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _toggleNavigation,
                ),
                InkWell(
                  onTap: () async {
                    // กำหนดพิกัดเป้าหมาย (ตัวอย่าง: สยามพารากอน)
                    final destination = Destinations(
                      waypoints: [
                        NavigationWaypoint.withLatLngTarget(
                          title: "Siam Paragon",
                          target: LatLng(latitude: 13.860482, longitude: 100.707373),
                        ),
                      ],
                      displayOptions: NavigationDisplayOptions(
                        showDestinationMarkers: true,
                        showTrafficLights: true,
                        showStopSigns: true,
                      ),
                      routingOptions: RoutingOptions(
                        travelMode: NavigationTravelMode.driving,
                        avoidHighways: true,
                        avoidTolls: true,
                        avoidFerries: true,
                      ),
                    );
                    // var location = await _controller!.getMyLocation();
                    // print(location);
                    // LatLng _destination = LatLng(
                    //   latitude: destination.waypoints.first.target!.latitude,
                    //   longitude: destination.waypoints.first.target!.longitude,
                    // );
                    // LatLng _currentLocation = LatLng(latitude: location!.latitude, longitude: location.longitude);
                    // final points = await getRoutePoints(_currentLocation, _destination);
                    // //
                    // //
                    // print(points);
                    // if (points.isNotEmpty) {
                    //   final bounds = _boundsFromLatLngList(points);
                    //   await _controller!.animateCamera(CameraUpdate.newLatLngBounds(bounds, padding: 50));
                    // }
                    await GoogleMapsNavigator.setDestinations(destination);
                    await _controller?.showRouteOverview();
                    await _controller?.setPadding(EdgeInsets.all(100));
                  },
                  child: Material(
                    color: Colors.white,
                    elevation: 10,
                    shadowColor: CupertinoColors.systemGrey6,
                    shape: CircleBorder(),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'เส้นทาง',
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold, height: 1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 3. Start/Stop Logic
  void _toggleNavigation() async {
    if (_controller == null) return;

    if (_isNavigating) {
      // await GoogleMapsNavigator!.stopNavigation();
      await GoogleMapsNavigator.stopGuidance();
      await GoogleMapsNavigator.simulator.pauseSimulation();
      setState(() => _isNavigating = false);
    } else {
      // เริ่มนำทาง
      if (_controller != null) {
        await _controller!.setNavigationHeaderEnabled(true);
        await _controller!.setNavigationFooterEnabled(false);
        await _controller!.setSpeedometerEnabled(true);
        await _controller!.followMyLocation(CameraPerspective.tilted);
        await _controller!.setNavigationUIEnabled(true);
      }
      await GoogleMapsNavigator.startGuidance();
      await GoogleMapsNavigator.simulator.simulateLocationsAlongExistingRouteWithOptions(
        SimulationOptions(speedMultiplier: 5),
      );

      // await GoogleMapsNavigator.startGuidance().then((value) {
      //   GoogleMapsNavigator.stopGuidance();
      // });
      // await GoogleMapsNavigator.simulator
      //     .simulateLocationsAlongExistingRouteWithOptions(SimulationOptions(speedMultiplier: 5))
      //     .then((value) {
      //       setState(() => _isNavigating = false);
      //     });

      setState(() => _isNavigating = true);
    }
  }

  Future<List<LatLng>> getRoutePoints(LatLng origin, LatLng destination) async {
    final apiKey = 'AIzaSyDHHnoFgRbZzudVXem5OKNRVxxKAmHEmlE';
    final url =
        'https://maps.googleapis.com/maps/api/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=$apiKey';
    final dio = Dio();
    final response = await dio.get(url);
    print('getRoutePoints');
    print(url);
    print(response);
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

      poly.add(LatLng(latitude: lat / 1E5, longitude: lng / 1E5));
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

    return LatLngBounds(
      southwest: LatLng(latitude: minLat, longitude: minLng),
      northeast: LatLng(latitude: maxLat, longitude: maxLng),
    );
  }
}
