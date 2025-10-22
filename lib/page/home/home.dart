import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;
import 'package:washlover_driver/page/home/driverpage.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

import 'controller.dart'; // ถ้าคุณใช้ map style

class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  @override
  ConsumerState createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {

  String _orderCodes = '';
  int _acceptedOrders = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isOnline = ref.watch(isOnlineProvider);
      if(isOnline){
        ref.read(getAllDestinationProvider.notifier).get();
      }
    });
  }



  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final isOnline = ref.watch(isOnlineProvider);
    final isOnlineNotifier = ref.watch(isOnlineProvider.notifier);
    final positionAsyncValue = ref.watch(locationStreamProvider);
    final listMarker = ref.watch(listMarkerProvider);
    final distancesAsync = ref.watch(calculatedDistancesProvider);
    final googleMap = ref.watch(googleMapProvider);
    final polylines = ref.read(polylinesProvider);

    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Image.asset('assets/icons/app_icon.png', height: 40),
                      Text(
                        'คุณ ทดสอบ',

                        style: Theme.of(context).textTheme.titleMedium!.copyWith(color: Colors.black54, fontWeight: FontWeight.bold, ),
                      ),
                    ],
                  ),
                  Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 5,
                          children: [
                            Icon(Icons.circle, color: !isOnline ? Colors.red : Colors.green,),                            Text(
                              !isOnline ? "ออฟไลน์" : "ออนไลน์",
                              style: Theme.of(context).textTheme.titleMedium!.copyWith(color: !isOnline ? Colors.red : Colors.green, fontWeight: FontWeight.bold,),
                            ),
                          ],
                        ),


                ],
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: !isOnline
                      ? Container(
                          color: Colors.grey[100], // ✅ พื้นหลังสีเทา
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: <Widget>[
                                  Column(
                                    spacing: 10,
                                    children: [
                                      Icon(
                                        Icons.mobile_off_rounded, // ไอคอนปลั๊ก
                                        size: 100,
                                        color: Colors.red,
                                      ),
                                      Text(
                                        'Offline',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.grey, fontWeight: FontWeight.bold, height: 1),
                                      ),
                                    ],
                                  ),

                                  GestureDetector(
                                    onTap: () {
                                      isOnlineNotifier.state = !isOnline;
                                      if (!isOnline) {
                                        ref.read(getAllDestinationProvider.notifier).get();
                                      }
                                    },
                                    child: Card(
                                      color: !isOnline ? Colors.red : Colors.green,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 4,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              !isOnline ? "เปิดออนไลน์" : "ออนไลน์",
                                              style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.white, fontWeight: FontWeight.bold, height: 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Text(
                                    'สถานะของคุณออฟไลน์ "กรุณาเปิดออนไลน์" \'เปิดเมนูเพื่อให้สถานะออนไลน์จึงสามารถเห็นรายการเรียกซักจากลูกค้าได้',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 16, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : positionAsyncValue.when(
                          data: (Position position) {
                            print('position---home');
                            print(position);


                            LatLng? userLocation = LatLng(position.latitude, position.longitude);

                            return GoogleMap(

                              initialCameraPosition: CameraPosition(target: userLocation!, zoom: 12),
                              markers:  Set<Marker>.of(listMarker),
                              polylines: polylines.polylines,
                              onMapCreated: (controller) {
                                ref.read(googleMapProvider.notifier).state = controller;
                                // _initMarkers();
                                print('userLocation');
                                print(userLocation);

                                controller.animateCamera(CameraUpdate.newLatLngZoom(userLocation!, 14.0));

                              },rotateGesturesEnabled: true,

                              myLocationEnabled: true,
                              myLocationButtonEnabled: true,
                              zoomControlsEnabled: false,
                            );
                          },


                    loading: () {
                      return Center(
                        child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: xColors.color1),
                      );
                    },
                    error: (error, s) {
                      return Center(child: Text(error.toString()));
                    },
                        ),
                ),


                if (isOnline)
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: distancesAsync.when(
                    data: (list) {
                      // print('list-----4');
                      // print(list);
                      if(list.isNotEmpty){

                        return SizedBox(
                          height: sizeH * .2,
                          child: PageView.builder(

                            controller: PageController(viewportFraction: 0.9,),
                            itemCount: list.length,


                            itemBuilder: (_, i) {
                              return _buildOrderCard(list[i]);
                            },
                          ),
                        );
                      }
                      else{
                        return Container();
                      }

                    },
                    error: (error, stackTrace) {
                      return Container(child: Text(error.toString()));
                    },
                    loading: () {
                      return Container();
                    },
                  ),
                ),

                if (_acceptedOrders > 0)
                  Positioned(
                    top: 40,
                    left: 30,
                    child: GestureDetector(
                      onTap: () {
                        print("Red button pressed!");
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const driverpage()));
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
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), spreadRadius: 2, blurRadius: 5, offset: const Offset(0, 3))],
                                ),
                                child: const Center(child: Icon(Icons.local_shipping, size: 50, color: Colors.white)),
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
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // 🧾 แสดงรหัสที่รับมา
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.orange),
                            ),
                            child: Text(
                              _orderCodes.trim(), // ตัด \n ด้านท้าย
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 14, color: Colors.orange, fontWeight: FontWeight.w500),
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
  Widget _buildOrderCard(Map<String, dynamic> order,) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final distanceKm = (order['distanceInMeters']  / 1000).toStringAsFixed(2);
    final setPolyLine = ref.watch(setPolyLineProvider);
    return Card(
      elevation: 6,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.all(0),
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
                     // padding: EdgeInsets.all(10),
                      height: sizeH * .05,
                      width: sizeH * .05,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                      child: Text(order['id'].toString(),
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold, height: 1),),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${distanceKm} กม.',
                      style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    _buildProfileAndStats(order['status']),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order['device_id'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

                      Row(
                        children:  [
                          Icon(Icons.timelapse, color: Colors.amber, size: 20),
                          SizedBox(width: 4),
                          Text(order['set_at'] ?? '', style: TextStyle(fontSize: 14)),
                        ],
                      ),

                      Row(
                        children:  [
                          Icon(Icons.location_on, color: Colors.grey, size: 18),
                          SizedBox(width: 4),
                          Text(order['latitude'].toString(), style: TextStyle(fontSize: 14)),
                        ],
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
                  child: setPolyLine.isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator.adaptive(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 3,
                    ),
                  )
                      : TextButton.icon(
                    onPressed: setPolyLine.isLoading
                        ? null
                        : () {
                          ref.read(destinationProvider.notifier).state = order;
                          var destination = ref.watch(destinationProvider);
                          print('destination-----x2');
                          print(destination);
                          if(destination.isNotEmpty){
                            ref.read(setPolyLineProvider.notifier).getData();
                          }

                        },
                    icon: const Icon(Icons.pin_drop, color: Colors.orangeAccent),
                    label: const Text('ระยะทาง', style: TextStyle(color: Colors.orangeAccent, fontSize: 16)),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.grey[100],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24),side: BorderSide(color: Colors.orangeAccent)),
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
                        _orderCodes += '#WASH${order['id'].toString().padLeft(8, '0')}\n';
                        _acceptedOrders++;
                      });
                    },
                    icon: const Icon(Icons.work_outline, color: Colors.white),
                    label: const Text('รับงาน', style: TextStyle(color: Colors.white, fontSize: 16)),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
}


