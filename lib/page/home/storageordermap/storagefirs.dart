import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class ScheduleJamesUi extends StatefulWidget {
  const ScheduleJamesUi({super.key});

  @override
  _ScheduleJamesUiState createState() => _ScheduleJamesUiState();
}

class _ScheduleJamesUiState extends State<ScheduleJamesUi> {
  GoogleMapController? _mapController;

  final LatLng _currentLocation = const LatLng(13.7731744, 100.7057792);
  final bool _locationPermissionGranted = false;

  List<Map<String, dynamic>> _orders = [];
  Set<Marker> _markers = {
    const Marker(
      markerId: MarkerId('james_location'),
      position: LatLng(13.7563, 100.5018),
      infoWindow: InfoWindow(title: 'James Carter'),
    ),
  };

  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _loadMarkers();
  }

  Future<void> _loadMarkers() async {
    final points = await _fetchPoints();

    _orders = List.generate(points.length, (i) {
      return {
        "id": i + 1,
        "title": "ออเดอร์ #${i + 1}",
        "detail": "รายละเอียดงาน ${i + 1}",
        "lat": points[i]['lat'],
        "lng": points[i]['lng'],
      };
    });

    setState(() {});
    _addMarkers(points);

    if (points.length >= 2) {
      // ✅ วาดเส้นตามถนนจาก origin -> waypoints -> destination
      await _getPolylineRoute(points);
    }

    if (points.isNotEmpty) {
      final bounds = _getBounds(points);
      _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
  }

  Future<List<Map<String, double>>> _fetchPoints() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      {'lat': 13.775, 'lng': 100.705},
      {'lat': 13.770, 'lng': 100.710},
      {'lat': 13.775, 'lng': 100.705}, // Origin
      {'lat': 13.780, 'lng': 100.715}, // Waypoint 1
      {'lat': 13.770, 'lng': 100.720}, // Waypoint 2
      {'lat': 13.765, 'lng': 100.710}, // Destination
    ];
  }

  LatLngBounds _getBounds(List<Map<String, double>> points) {
    final lats = points.map((p) => p['lat']!).toList();
    final lngs = points.map((p) => p['lng']!).toList();
    return LatLngBounds(
      northeast: LatLng(
        lats.reduce((a, b) => a > b ? a : b),
        lngs.reduce((a, b) => a > b ? a : b),
      ),
      southwest: LatLng(
        lats.reduce((a, b) => a < b ? a : b),
        lngs.reduce((a, b) => a < b ? a : b),
      ),
    );
  }

  void _addMarkers(List<Map<String, double>> points) async {
    for (int i = 0; i < points.length; i++) {
      final icon = await _createMarkerBitmap('${i + 1}');
      _markers.add(
        Marker(
          markerId: MarkerId('m$i'),
          position: LatLng(points[i]['lat']!, points[i]['lng']!),
          infoWindow: InfoWindow(title: 'จุดที่ ${i + 1}'),
          icon: icon,
        ),
      );
    }
    setState(() {});
  }

  // ติดตรงนี้ poyline หลายๆๆจุด --------------------------------------------------
  Future<void> _getPolylineRoute(List<Map<String, double>> points) async {
    if (points.length < 2) return;

    final origin = PointLatLng(points.first['lat']!, points.first['lng']!);
    final destination = PointLatLng(points.last['lat']!, points.last['lng']!);

    final intermediates = points
        .sublist(1, points.length - 1)
        .map(
          (point) =>
              PolylineWayPoint(location: "${point['lat']},${point['lng']}"),
        )
        .toList();

    final polylinePoints = PolylinePoints(
      apiKey: "AIzaSyBF058dNvS_jaxJRp_buRM5DoPaVojsmEs",
    );

    final request = RoutesApiRequest(
      origin: origin,
      destination: destination,
      travelMode: TravelMode.driving,
      intermediates: intermediates, // จุดแวะ (waypoints)
      routeModifiers: RouteModifiers(avoidHighways: false, avoidTolls: false),
      routingPreference: RoutingPreference.trafficAware,
      units: Units.metric,
      polylineQuality: PolylineQuality.highQuality,
      computeAlternativeRoutes: false,
    );

    final response = await polylinePoints.getRouteBetweenCoordinatesV2(
      request: request,
    );

    if (response.routes.isNotEmpty) {
      final route = response.routes.first;
      final polylinePointsList = route.polylinePoints ?? [];

      final polylineCoordinates = polylinePointsList
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();

      setState(() {
        _polylines.clear();
        _polylines.add(
          Polyline(
            polylineId: const PolylineId('route_v2'),
            color: Colors.blue,
            width: 5,
            points: polylineCoordinates,
          ),
        );
      });

      // Optional: แสดงข้อมูลระยะทาง / เวลา
      print('🚗 Distance: ${route.distanceKm} km');
      print('⏱ Duration: ${route.durationMinutes} minutes');
    } else {
      print('❌ Route API Error: ${response.errorMessage}');
    }
  }
  // ติดตรงนี้ poyline หลายๆๆจุด --------------------------------------------------

  Future<BitmapDescriptor> _createMarkerBitmap(String text) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = 100.0;

    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2,
      Paint()..color = Colors.blue,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 50,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        size / 2 - textPainter.width / 2,
        size / 2 - textPainter.height / 2,
      ),
    );

    final image = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentLocation,
                zoom: 14,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
              },
              markers: _markers,
              polylines: _polylines,
              myLocationEnabled: _locationPermissionGranted,
              myLocationButtonEnabled: _locationPermissionGranted,
            ),
          ),

          // AppBar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AppBar(
              backgroundColor: Colors.blue,
              elevation: 0,
              leading: Builder(
                builder: (context) => GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(left: 16, top: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              title: const Text(
                '18 Age 2025',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 16, top: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite_border, color: Colors.white),
                ),
              ],
            ),
          ),

          // Content (Profile + Booking)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: true, // 👈 ทำให้ไม่รับ input ใด ๆ
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height:
                          MediaQuery.of(context).padding.top + kToolbarHeight,
                    ),
                    _buildProfileAndStats(),
                    _buildBookingDetails(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAndStats() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          // Rating
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(left: 16.0, top: 450),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            ),
          ),

          // Stat Cards
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildStatCard(
                  icon: Icons.date_range,
                  value: '30/8/25',
                  label: 'Date Time',
                  color: const Color(0xFFFBE9E7),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  icon: Icons.time_to_leave,
                  value: '30 Min',
                  label: 'Times',
                  color: const Color(0xFFEDE7F6),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  icon: Icons.people,
                  value: '2 PO',
                  label: 'Customers',
                  color: const Color(0xFFE0F2F7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      width: 100,
      height: 90,
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.orange, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: Colors.grey[700]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingDetails() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Name, Location, Price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Text(
                          '#WASH2354RT',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(Icons.verified, color: Colors.blue, size: 20),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        Text(
                          'Kottayam, Kerala, thialand',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  '\ ฿159 / บาท',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // House Size Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'House Size (1)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'เกินระยะเวลา',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: 65,
              min: 65,
              max: 1450,
              activeColor: Colors.green,
              inactiveColor: Colors.green.withOpacity(0.3),
              onChanged: (newValue) {},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Driver ( 15 นาที)',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text('Customer', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            ),

            Slider(
              value: 65,
              min: 65,
              max: 1450,
              activeColor: Colors.blue,
              inactiveColor: Colors.blue.withOpacity(0.3),
              onChanged: (newValue) {},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Customer ( 15 นาที )',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text('Washlover ', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Divider(
              color: Color.fromARGB(255, 229, 229, 229),
              thickness: 1,
              height: 20,
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Text(
                          '#WASH2354RT',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(Icons.verified, color: Colors.blue, size: 20),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        Text(
                          'Kottayam, Kerala, thialand',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  '\ ฿190 / บาท',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // House Size Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'House Size (2)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'เกินระยะเวลา',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: 65,
              min: 65,
              max: 1450,
              activeColor: Colors.green,
              inactiveColor: Colors.green.withOpacity(0.3),
              onChanged: (newValue) {},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Driver ( 15 นาที)',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text('Customer', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            ),

            Slider(
              value: 65,
              min: 65,
              max: 1450,
              activeColor: Colors.blue,
              inactiveColor: Colors.blue.withOpacity(0.3),
              onChanged: (newValue) {},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Customer ( 15 นาที )',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text('Washlover ', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Divider(
              color: Color.fromARGB(255, 229, 229, 229),
              thickness: 1,
              height: 20,
            ),
          ],
        ),
      ),
    );
  }
}
