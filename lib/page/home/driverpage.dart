import 'dart:async';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Widget สำหรับแสดงข้อมูลผู้ติดต่อ
class ContactInfoCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final Color iconColor;
  final TextStyle? textStyle;

  const ContactInfoCard({
    Key? key,
    required this.name,
    required this.icon,
    required this.iconColor,
    this.textStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          // รูปไอคอนแทนรูปโปรไฟล์
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10.0),

          // ชื่อผู้ติดต่อ
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          // ปุ่มโทรศัพท์
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.phone, color: Colors.blue, size: 20),
          ),
        ],
      ),
    );
  }
}

class driverpage extends StatefulWidget {
  const driverpage({super.key});

  @override
  _driverpageState createState() => _driverpageState();
}

class _driverpageState extends State<driverpage> {
  late GoogleMapController mapController;
  final LatLng driverLocation = const LatLng(13.7563, 100.5018);
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  final List<Map<String, dynamic>> stationData = [
    {
      "stationName": "company washlover",
      "timeMain": "5 min",
      "timeNext": "washlover",
      "isReached": true,
      "isLast": false,
      "lat": 13.7290,
      "lng": 100.7833,
      "location": '1',
    },
    {
      "stationName": "ลาดกระบัง",
      "timeMain": "10 min",
      "timeNext": "ลาดกระบัง ตลาดคลอง",
      "isReached": true,
      "isLast": false,
      "order": "#LK123456",
      "number": "1",
      "lat": 13.7280,
      "lng": 100.7935,
      "location": '2',
    },
    {
      "stationName": "หอพักมอริมคลอง",
      "timeMain": "15 min",
      "timeNext": "หอพักมอริมคลอง",
      "isReached": false,
      "isLast": false,
      "order": "#LK7891011",
      "number": "2",
      "lat": 13.7205,
      "lng": 100.7940,
      "location": '3',
    },
    {
      "stationName": "สาขาริมมอ",
      "timeMain": "20 min",
      "timeNext": "สาขาริมมอ",
      "isReached": false,
      "isLast": false,
      "number": "3",
      "lat": 13.7322,
      "lng": 100.7967,
      "location": '4',
    },
    {
      "stationName": "สำเร็จ",
      "timeMain": "25 min",
      "timeNext": "สำเร็จ",
      "isReached": false,
      "isLast": true,
      "number": "4",
      "lat": 13.7350,
      "lng": 100.7800,
      "location": '5',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadMarkersAndPolyline().then((_) {
      _loadPolylineFromAPI();
    });
  }

  Future<BitmapDescriptor> createCustomMarker(String number) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final Size size = Size(80, 80);

    final Paint circlePaint = Paint()..color = Colors.blue;
    canvas.drawCircle(size.center(Offset.zero), 30, circlePaint);

    if (number.isNotEmpty) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: number,
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          size.width / 2 - textPainter.width / 2,
          size.height / 2 - textPainter.height / 2,
        ),
      );
    }

    final img = await recorder.endRecording().toImage(80, 80);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }

  Future<void> _loadMarkersAndPolyline() async {
    Set<Marker> tempMarkers = {};

    // 🔽 เรียง stationData ตาม location (String → int)
    final sortedStations = List<Map<String, dynamic>>.from(stationData)
      ..sort(
        (a, b) => int.parse(a['location']).compareTo(int.parse(b['location'])),
      );

    for (final station in sortedStations) {
      // เอาหมายเลขจาก location มาใช้แทน number
      final number = station['location']; // เปลี่ยนจาก station['number']

      final customIcon = await createCustomMarker(number);

      final position = LatLng(station['lat'], station['lng']);

      tempMarkers.add(
        Marker(
          markerId: MarkerId(station['stationName']),
          position: position,
          icon: customIcon,
          infoWindow: InfoWindow(title: station['stationName']),
        ),
      );
    }

    // โหลดเส้น polyline หลังจาก marker
    setState(() {
      _markers = tempMarkers;
    });

    if (tempMarkers.isNotEmpty) {
      final bounds = _getLatLngBounds(
        tempMarkers.map((m) => m.position).toList(),
      );
      mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
    }
  }

  LatLngBounds _getLatLngBounds(List<LatLng> positions) {
    final southwestLat = positions
        .map((p) => p.latitude)
        .reduce((a, b) => a < b ? a : b);
    final southwestLng = positions
        .map((p) => p.longitude)
        .reduce((a, b) => a < b ? a : b);
    final northeastLat = positions
        .map((p) => p.latitude)
        .reduce((a, b) => a > b ? a : b);
    final northeastLng = positions
        .map((p) => p.longitude)
        .reduce((a, b) => a > b ? a : b);

    return LatLngBounds(
      southwest: LatLng(southwestLat, southwestLng),
      northeast: LatLng(northeastLat, northeastLng),
    );
  }

  Future<List<LatLng>> getRoutePoints(LatLng start, LatLng end) async {
    final apiKey =
        'AIzaSyBF058dNvS_jaxJRp_buRM5DoPaVojsmEs';
    final url =
        'https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&key=$apiKey';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['routes'].isNotEmpty) {
        final points = data['routes'][0]['overview_polyline']['points'];
        return decodePolyline(points);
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
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      final latitude = lat / 1E5;
      final longitude = lng / 1E5;
      poly.add(LatLng(latitude, longitude));
    }
    return poly;
  }

  Future<void> _loadPolylineFromAPI() async {
    // หา index ของสถานีสุดท้ายที่ isReached == true
    int lastReachedIndex = -1;

    for (int i = stationData.length - 1; i >= 0; i--) {
      if (stationData[i]['isReached'] == true) {
        lastReachedIndex = i;
        break;
      }
    }

    // ถ้าไม่เจอ หรือเป็นตัวสุดท้ายอยู่แล้ว → ไม่ต้องลากเส้น
    if (lastReachedIndex == -1 || lastReachedIndex == stationData.length - 1) {
      print("ไม่พบสถานี isReached == true ที่ลากเส้นต่อได้");
      return;
    }

    // ดึงตำแหน่ง start และ end
    final start = LatLng(
      stationData[lastReachedIndex]['lat'],
      stationData[lastReachedIndex]['lng'],
    );
    final end = LatLng(
      stationData[lastReachedIndex + 1]['lat'],
      stationData[lastReachedIndex + 1]['lng'],
    );

    final segmentPoints = await getRoutePoints(start, end);

    setState(() {
      _polylines = {
        Polyline(
          polylineId: PolylineId('next_route'),
          points: segmentPoints,
          color: Colors.orange,
          width: 5,
        ),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: driverLocation,
                zoom: 14.0,
              ),
              onMapCreated: (controller) {
                mapController = controller;
                _loadMarkersAndPolyline();
              },
              markers: _markers,
              polylines: _polylines,
            ),
          ),

          Positioned(
            child: Container(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).padding.top + kToolbarHeight,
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
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(left: 16.0, top: 340),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const SizedBox(width: 8),
                _buildStatCard(
                  icon: Icons.pin_drop,
                  value: '30 Min',
                  label: 'PO 1',
                  color: const Color(0xFFEDE7F6),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  icon: Icons.pin_drop,
                  value: '...',
                  label: 'PO 2',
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
            const SizedBox(height: 0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'กำลังค้นหาระยะทาง : ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'ระยะเวลา:2222222',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {},
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.navigation, color: Colors.white, size: 20),
                      SizedBox(width: 2),
                      Text(
                        "เส้นทาง",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Divider(color: Colors.grey[200]),
            SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: stationData.map((station) {
                  return _buildStationItem(
                    stationName: station['stationName'],
                    timeMain: station['timeMain'],
                    timeNext: station['timeNext'],
                    isReached: station['isReached'],
                    isLast: station['isLast'],
                    order: station['order'],
                    number: station['number'],
                  );
                }).toList(),
              ),
            ),
            Divider(color: Colors.grey[200]),
            _buildStep(),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

// Widget ที่แก้ไขแล้ว
Widget _buildStationItem({
  required String stationName,
  required String timeMain,
  required String timeNext,
  required bool isReached,
  required bool isLast, // เพิ่มตรงนี้
  String? order,
  String? number,
}) {
  final Color lineColor = isReached
      ? Colors.orange
      : const Color.fromARGB(139, 158, 158, 158);
  final Color dotColor = isReached
      ? Colors.orange
      : const Color.fromARGB(139, 158, 158, 158);

  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Column(
        children: [
          Container(
            width: 12,
            height: 18,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          // Container(width: 2.0, height: 67.0, color: lineColor),
          if (!isLast) // แสดงเส้นแนวตั้งเฉพาะถ้าไม่ใช่จุดสุดท้าย
            Container(width: 2.0, height: 67.0, color: lineColor),
        ],
      ),
      const SizedBox(width: 10.0),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ด้านซ้าย
                Text(
                  stationName,
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // ด้านขวา
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(
                            text: timeMain + '  ',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const TextSpan(
                            text: '(14:06)',
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ],
                      ),
                    ),
                    if (order == null)
                      Text(
                        timeNext,
                        style: const TextStyle(
                          fontSize: 14.0,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (order != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // ซ้าย: icon + order text
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(
                          8.0,
                        ), // ระยะห่างภายในวงกลม
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                        ),
                        child: Text(
                          '${number}', // ใส่เลขที่ต้องการ
                          style: const TextStyle(
                            color: Colors.white, // สีฟ้า
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 3.0,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange[400], // สีพื้นหลังของ badge
                          borderRadius: BorderRadius.circular(12.0), // มุมโค้ง
                        ),
                        child: Text(
                          '$order',
                          style: const TextStyle(
                            color: Colors.white, // ตัวหนังสือสีขาว
                            fontSize: 14.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 10,
                      ), // ระยะห่างระหว่างไอคอนและข้อความ
                      Container(
                        padding: const EdgeInsets.all(8.0),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          // color:  Colors.grey[200], // สีพื้นหลังของวงกลม
                          color: Colors.green,
                        ),
                        child: const Icon(
                          Icons.phone,
                          color: Colors.white,
                          size: 20.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            if (order != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '0987654321',
                    style: const TextStyle(fontSize: 10.0, color: Colors.grey),
                  ),
                ],
              ),
            SizedBox(height: 8),
          ],
        ),
      ),
    ],
  );
}

Widget _buildStep() {
  return Center(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: ElevatedButton(
        onPressed: () {
          // ใส่โค้ดเมื่อปุ่มถูกกดที่นี่
          print('ปุ่มถูกกดแล้ว!');
        },
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.green, // สีพื้นหลังปุ่ม
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50.0), // ทำให้เป็นรูปทรงแคปซูล
          ),
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
          elevation: 5, // เพิ่มเงาให้ปุ่ม
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min, // ทำให้ขนาดพอดีกับเนื้อหา
          children: const [
            Icon(Icons.pin_drop, color: Colors.white, size: 25.0),
            SizedBox(width: 6), // ระยะห่างระหว่างไอคอนกับข้อความ
            Text(
              'ถึง หอพักมอสารคาม',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ),
  );
}
