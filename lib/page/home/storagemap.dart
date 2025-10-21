import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as https;
import 'package:intl/intl.dart';

class StorageMap extends StatefulWidget {
  const StorageMap({super.key});

  @override
  State<StorageMap> createState() => _StorageMapState();
}

class _StorageMapState extends State<StorageMap> {
  GoogleMapController? _mapController;
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};
  String _loadingText = '';

  Timer? _timer; // ⏱️ ใช้เก็บตัวจับเวลา
  // DateTime? _selectedDate;
   DateTime _selectedDate = DateTime.now();

  static const LatLng _initialPosition = LatLng(13.7563, 100.5018);

  @override
  void initState() {
    super.initState();
    _loadDeviceRoute(); // โหลดครั้งแรกทันที
    _timer = Timer.periodic(Duration(seconds: 5), (_) {
      _loadDeviceRoute(); // โหลดซ้ำทุก 5 วิ
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // ยกเลิก Timer เมื่อปิดหน้า
    super.dispose();
  }

  void _clearMap() {
    _polylines.clear();
    _markers.clear();
  }

  Future<void> _loadDeviceRoute() async {
    try {
      final url = Uri.parse(
        'https://gps.adokub.com/api/locations?device_id=UAYP',
      );
      final response = await https.get(url);

      if (response.statusCode != 200) {
        throw Exception('Network error');
      }

      if (!response.body.trim().startsWith('[')) {
        throw FormatException('Response is not a valid JSON array');
      }

      final List<dynamic> locations = jsonDecode(response.body);

      if (locations.isEmpty) {
        setState(() {
          _loadingText = 'ไม่พบข้อมูลตำแหน่งสำหรับอุปกรณ์นี้';
        });
        return;
      }

      List<LatLng> coordinates = locations
          .map((loc) => LatLng(loc['latitude'], loc['longitude']))
          .toList();

      LatLng start = coordinates.first;
      LatLng end = coordinates.last;

      setState(() {
        _clearMap();

        _polylines.add(
          Polyline(
            polylineId: PolylineId('device_route'),
            points: coordinates,
            color: Colors.orange,
            width: 4,
          ),
        );
        _markers.add(
          Marker(
            markerId: MarkerId('end'),
            position: end,
            infoWindow: InfoWindow(title: 'จุดล่าสุด'),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
          ),
        );
        _markers.add(
          Marker(
            markerId: MarkerId('start'),
            position: start,
            infoWindow: InfoWindow(title: 'จุดเริ่มต้น'),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure,
            ),
          ),
        );

        _loadingText = '';
      });

      if (_mapController != null && coordinates.length >= 2) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngBounds(
            _getBoundsFromLatLngList(coordinates),
            50,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _loadingText = 'เกิดข้อผิดพลาดในการโหลดข้อมูล';
      });
      print('❌ Error fetching locations: $e');
    }
  }

  LatLngBounds _getBoundsFromLatLngList(List<LatLng> list) {
    double x0 = list.first.latitude, x1 = list.first.latitude;
    double y0 = list.first.longitude, y1 = list.first.longitude;

    for (LatLng latLng in list) {
      if (latLng.latitude > x1) x1 = latLng.latitude;
      if (latLng.latitude < x0) x0 = latLng.latitude;
      if (latLng.longitude > y1) y1 = latLng.longitude;
      if (latLng.longitude < y0) y0 = latLng.longitude;
    }

    return LatLngBounds(southwest: LatLng(x0, y0), northeast: LatLng(x1, y1));
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      _loadDeviceRoute(); // โหลดเส้นใหม่ตามวัน
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedSelectedDate = DateFormat(
      'dd MMM yyyy',
      'en_US',
    ).format(_selectedDate);
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (controller) => _mapController = controller,
            initialCameraPosition: CameraPosition(
              target: _initialPosition,
              zoom: 16,
            ),
            polylines: _polylines,
            markers: _markers,
          ),
          Positioned(
            top: 10,
            left: 16,
            right: 16,
            child: GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue[400],
                  borderRadius: BorderRadius.circular(16.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.calendar_today, color: Colors.white),
                    Text(
                      _selectedDate != null
                          ? 'วันที่: ${_selectedDate!.toLocal().toString().split(' ')[0]}'
                          : 'เลือกวันที่',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                    Icon(Icons.arrow_drop_down, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
