import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;
import 'package:washlover_driver/page/home/driverpage.dart'; // ถ้าคุณใช้ map style

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  String _orderCodes = '';
  int _acceptedOrders = 0;

  final LatLng _currentLocation = LatLng(13.7731744, 100.7057792);
  bool isOnline = true;

  final List<Map<String, dynamic>> _orders = [
    {
      'id': '1',
      'lat': 13.775,
      'lng': 100.705,
      'title': '#WASH987u6863372',
      'detail': 'จุดรับสินค้า: ร้านแกงใต้, จุดส่งสินค้า: ซอยราม 121',
      'status': 'ไปส่ง',
    },
    {
      'id': '2',
      'lat': 13.770,
      'lng': 100.710,
      'title': '#WASH987u6863372',
      'detail': 'จุดรับ: สำนักงานไปรษณีย์, จุดส่ง: บ้านลูกค้า',
      'status': 'ไปรับ',
    },
    {
      'id': '3',
      'lat': 13.780,
      'lng': 100.715,
      'title': '#WASH987u6863372',
      'detail': 'จุดรับ: ออฟฟิศ B, จุดส่ง: ตึก D',
      'status': 'ไปรับ',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initMarkers();
  }

  Future<void> _initMarkers() async {
    final markers = <Marker>{};
    for (var order in _orders) {
      final icon = await _createMarkerBitmap(order['id']);
      markers.add(
        Marker(
          markerId: MarkerId('m${order['id']}'),
          position: LatLng(order['lat'], order['lng']),
          icon: icon,
          infoWindow: InfoWindow(
            title: order['title'],
            snippet: order['detail'],
          ),
        ),
      );
    }
    setState(() => _markers = markers);
    if (_orders.isNotEmpty) {
      final bounds = _boundsFromLatLngList(
        _orders.map((o) => LatLng(o['lat'], o['lng'])).toList(),
      );
      _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
  }

  Future<BitmapDescriptor> _createMarkerBitmap(String text) async {
    const size = 100.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // วาดวงกลมสีฟ้า
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2,
      Paint()..color = Colors.blue,
    );

    // วาดข้อความตรงกลาง
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 40,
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
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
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
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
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

  Future<List<LatLng>> getRoutePoints(LatLng origin, LatLng destination) async {
    final apiKey = 'AIzaSyBF058dNvS_jaxJRp_buRM5DoPaVojsmEs';
    final url =
        'https://maps.googleapis.com/maps/api/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=$apiKey';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if ((data['routes'] as List).isNotEmpty) {
        final encodedPolyline =
            data['routes'][0]['overview_polyline']['points'];
        return decodePolyline(encodedPolyline);
      }
    }
    return [];
  }

  void _drawRouteTo(LatLng destination) async {
    final points = await getRoutePoints(_currentLocation, destination);
    if (points.isNotEmpty) {
      setState(() {
        _polylines = {
          Polyline(
            polylineId: const PolylineId('route'),
            points: points,
            color: Colors.orange,
            width: 5,
          ),
        };
      });
      final bounds = _boundsFromLatLngList(points);
      _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    return Card(
      elevation: 6,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.all(12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min, // ให้ขนาดพอดีกับเนื้อหา
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.pin_drop,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '9 กม.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildProfileAndStats(order['status']),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: const [
                          Icon(Icons.timelapse, color: Colors.amber, size: 20),
                          SizedBox(width: 4),
                          Text(
                            '28/08/25 11:29 น.',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),

                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          children: [
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Icon(
                                Icons.location_on,
                                color: Colors.grey,
                                size: 18,
                              ),
                            ),
                            WidgetSpan(child: SizedBox(width: 4)),
                            TextSpan(
                              text: order['detail'] ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TextButton.icon(
                    onPressed: () =>
                        _drawRouteTo(LatLng(order['lat'], order['lng'])),
                    icon: const Icon(
                      Icons.pin_drop,
                      color: Colors.orangeAccent,
                    ),
                    label: const Text(
                      'ระยะทาง',
                      style: TextStyle(
                        color: Colors.orangeAccent,
                        fontSize: 16,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TextButton.icon(
                    onPressed: () {
                      print('📦 รับงาน id: ${order['id']}');
                      setState(() {
                        _orderCodes +=
                            '#WASH${order['id'].toString().padLeft(8, '0')}\n';
                        _acceptedOrders++;
                      });
                    },
                    icon: const Icon(Icons.work_outline, color: Colors.white),
                    label: const Text(
                      'รับงาน',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  String? userPhone;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20,vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset('assets/images/logo.png', height: 40),
                  GestureDetector(
                    onTap: () => setState(() => isOnline = !isOnline),
                    child: Card(
                      color: isOnline ? Colors.red : Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.circle, color: Colors.white, size: 12),
                            const SizedBox(width: 6),
                            Text(
                              isOnline ? "ออฟไลน์" : "ออนไลน์",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // ElevatedButton.icon(
                  //   onPressed: () {},
                  //   label: Text(
                  //     userPhone ??
                  //         'Loading...', // Display the phone number or a loading text
                  //     style: TextStyle(color: Color(0xFFfdc607)),
                  //   ),
                  //   icon: Icon(Icons.account_circle, color: Color(0xFFfdc607)),
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.white,
                  //     padding: EdgeInsets.symmetric(
                  //       horizontal: 16,
                  //       vertical: 8,
                  //     ),
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(8),
                  //       side: BorderSide(color: Color(0xFFfdc607), width: 2),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [

                Positioned.fill(
                  child: isOnline
                      ? Container(
                          color: Colors.grey[100], // ✅ พื้นหลังสีเทา
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Icon(
                                    Icons.mobile_off_rounded, // ไอคอนปลั๊ก
                                    size: 100,
                                    color: Colors.red,
                                  ),
                                  const SizedBox(height: 40),

                                  const Text(
                                    'Offline',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  const Text(
                                    'สถานะของคุณออฟไลน์ "กรุณาเปิดออนไลน์" \'เปิดเมนูเพื่อให้สถานะออนไลน์จึงสามารถเห็นรายการเรียกซักจากลูกค้าได้',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _currentLocation,
                            zoom: 16,
                          ),
                          markers: _markers,
                          polylines: _polylines,
                          onMapCreated: (controller) {
                            _mapController = controller;
                            _initMarkers();
                          },
                          myLocationEnabled: false,
                          myLocationButtonEnabled: false,
                        ),
                ),

                // Positioned(
                //   top: 10,
                //   right: 16,
                //   child: GestureDetector(
                //     onTap: () => setState(() => isOnline = !isOnline),
                //     child: Card(
                //       color: isOnline ? Colors.red : Colors.green,
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(12),
                //       ),
                //       elevation: 4,
                //       child: Padding(
                //         padding: const EdgeInsets.symmetric(
                //           horizontal: 12,
                //           vertical: 8,
                //         ),
                //         child: Row(
                //           mainAxisSize: MainAxisSize.min,
                //           children: [
                //             const Icon(Icons.circle, color: Colors.white, size: 12),
                //             const SizedBox(width: 6),
                //             Text(
                //               isOnline ? "ออฟไลน์" : "ออนไลน์",
                //               style: const TextStyle(
                //                 color: Colors.white,
                //                 fontWeight: FontWeight.bold,
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   ),
                // ),

                if (isOnline == false)
                  Positioned(
                    bottom: 50,
                    left: 0,
                    right: 0,
                    child: SizedBox(
                      height: 230,
                      child: PageView.builder(
                        controller: PageController(viewportFraction: 0.8),
                        itemCount: _orders.length,
                        itemBuilder: (_, i) => _buildOrderCard(_orders[i]),
                      ),
                    ),
                  ),
                if (_acceptedOrders > 0)
                  Positioned(
                    top: 40,
                    left: 30,
                    child: GestureDetector(
                      onTap: () {
                        print("Red button pressed!");
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const driverpage()),
                        );
                      },
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // 🎯 ปุ่มหลัก
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  color: Colors.orange,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      spreadRadius: 2,
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.local_shipping,
                                    size: 50,
                                    color: Colors.white,
                                  ),
                                ),
                              ),

                              // 🔴 Badge (แสดงเลขจำนวนรับงาน)
                              Positioned(
                                top: -8,
                                right: 9,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 0),
                                  ),
                                  child: Text(
                                    '$_acceptedOrders',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // 🧾 แสดงรหัสที่รับมา
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.orange),
                            ),
                            child: Text(
                              _orderCodes.trim(), // ตัด \n ด้านท้าย
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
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
}

Widget _buildProfileAndStats(tatus) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tatus == 'ไปรับที่ลูกค้า')
          Text(
            '$tatus',
            style: TextStyle(
              color: Colors.orange, // เปลี่ยนสีตัวอักษรตรงนี้
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        if (tatus == 'ไปส่งที่ลูกค้า')
          Text(
            '$tatus',
            style: TextStyle(
              color: Colors.blue, // เปลี่ยนสีตัวอักษรตรงนี้
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
    ),
  );
}
