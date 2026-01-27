import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:washlover_driver/page/Layouts/controller.dart';
import 'package:washlover_driver/page/home/alert_comfirm.dart';
import 'package:washlover_driver/page/home/alert_endJob.dart';
import 'package:washlover_driver/page/home/controller.dart';
import 'package:washlover_driver/page/home/home.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class OrderHome extends ConsumerStatefulWidget {
  const OrderHome({super.key});

  @override
  ConsumerState<OrderHome> createState() => _OrderHomeState();
}

class _OrderHomeState extends ConsumerState<OrderHome> {
  int? _selectedIndex;
  int? _showMapIndex;
  final LatLng _currentLocation = LatLng(13.773, 100.702);
  final String googleApiKey = 'AIzaSyBF058dNvS_jaxJRp_buRM5DoPaVojsmEs';
  List<LatLng> _routePoints = [];
  GoogleMapController? _mapController;
  String _orderCodes = '';
  int _acceptedOrders = 0;

  // final List<Map<String, dynamic>> _orders = [
  //   {
  //     'id': '1',
  //     'lat': 13.775,
  //     'lng': 100.705,
  //     'title': '#WASH987u6863372',
  //     'detail': 'จุดรับสินค้า: ร้านแกงใต้, จุดส่งสินค้า: ซอยราม 121',
  //     'status': 'ไปส่ง',
  //     'time': '14:32',
  //     'distance': '4 กม.',
  //   },
  //   {
  //     'id': '2',
  //     'lat': 13.770,
  //     'lng': 100.710,
  //     'title': '#WASH987u6863372',
  //     'detail': 'จุดรับ: สำนักงานไปรษณีย์, จุดส่ง: บ้านลูกค้า',
  //     'status': 'ไปรับ',
  //     'time': '14:32',
  //     'distance': '2.3 กม.',
  //   },
  //   {
  //     'id': '3',
  //     'lat': 13.780,
  //     'lng': 100.715,
  //     'title': '#WASH987u6863372',
  //     'detail': 'จุดรับ: ออฟฟิศ B, จุดส่ง: ตึก D',
  //     'status': 'ไปรับ',
  //     'time': '16:10',
  //     'distance': '3.5 กม.',
  //   },
  //   {
  //     'id': '1',
  //     'lat': 13.775,
  //     'lng': 100.705,
  //     'title': '#WASH987u6863372',
  //     'detail': 'จุดรับสินค้า: ร้านแกงใต้, จุดส่งสินค้า: ซอยราม 121',
  //     'status': 'ไปส่ง',
  //     'time': '14:32',
  //     'distance': '4 กม.',
  //   },
  //   {
  //     'id': '2',
  //     'lat': 13.770,
  //     'lng': 100.710,
  //     'title': '#WASH987u6863372',
  //     'detail': 'จุดรับ: สำนักงานไปรษณีย์, จุดส่ง: บ้านลูกค้า',
  //     'status': 'ไปรับ',
  //     'time': '14:32',
  //     'distance': '2.3 กม.',
  //   },
  //   {
  //     'id': '3',
  //     'lat': 13.780,
  //     'lng': 100.715,
  //     'title': '#WASH987u6863372',
  //     'detail': 'จุดรับ: ออฟฟิศ B, จุดส่ง: ตึก D',
  //     'status': 'ไปรับ',
  //     'time': '16:10',
  //     'distance': '3.5 กม.',
  //   },
  // ];

  Future<List<LatLng>> getRoutePoints(LatLng start, LatLng end) async {
    final String url =
        'https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&key=$googleApiKey';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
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

  Future<void> _setRoute(LatLng start, LatLng end) async {
    final points = await getRoutePoints(start, end);
    setState(() {
      _routePoints = points;
    });
  }

  void _fitMapBounds(LatLng start, LatLng end) {
    final bounds = LatLngBounds(
      southwest: LatLng(
        start.latitude < end.latitude ? start.latitude : end.latitude,
        start.longitude < end.longitude ? start.longitude : end.longitude,
      ),
      northeast: LatLng(
        start.latitude > end.latitude ? start.latitude : end.latitude,
        start.longitude > end.longitude ? start.longitude : end.longitude,
      ),
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    });
  }

  IconData _getStatusIcon(int status) {
    switch (status) {
      case 2:
        return Icons.store_mall_directory_outlined;
      case 4:
        return Icons.delivery_dining;
      default:
        return Icons.help_outline;
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 2:
        return Colors.orange;
      case 4:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _buildConformButton(String title, String status, int index, double lat, double lng) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  print('รับงาน: $title');
                  setState(() {
                    _showMapIndex = null;
                    _orderCodes += '${title.toString().padLeft(8, '0')}\n';
                    _acceptedOrders++;
                  });
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('กดรับงาน'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  print('เปิดแผนที่: $status');

                  final LatLng orderLocation = LatLng(lat, lng);
                  final route = await getRoutePoints(_currentLocation, orderLocation);

                  setState(() {
                    _showMapIndex = index;
                    _routePoints = route;
                    _mapController = null;
                  });
                },
                icon: const Icon(Icons.pin_drop),
                label: const Text(
                  'แผนที่',
                  style: TextStyle(color: Colors.amber, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.amber,
                  side: const BorderSide(color: Colors.amber),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ],
          ),
          if (_showMapIndex == index)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: 200,
                  child: GoogleMap(
                    onMapCreated: (controller) {
                      _mapController = controller;
                      _fitMapBounds(_currentLocation, LatLng(lat, lng));
                    },

                    initialCameraPosition: CameraPosition(target: LatLng(lat, lng), zoom: 15),
                    markers: {
                      Marker(markerId: MarkerId('order_$index'), position: LatLng(lat, lng)),
                      Marker(
                        markerId: const MarkerId('current_location'),
                        position: _currentLocation,
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                        infoWindow: const InfoWindow(title: 'ตำแหน่งปัจจุบัน'),
                      ),
                    },
                    polylines: {
                      Polyline(
                        polylineId: const PolylineId('route'),
                        points: _routePoints.isNotEmpty ? _routePoints : [_currentLocation, LatLng(lat, lng)],
                        color: Colors.amber,
                        width: 5,
                      ),
                    },
                    zoomControlsEnabled: false,
                    myLocationButtonEnabled: false,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(apiStatusProvider.notifier).get();
      ref.read(getAllDestinationProvider.notifier).get();
    });
  }

  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final state = ref.watch(apiStatusProvider);
    // final distancesAsync = ref.watch(calculatedDistancesProvider);
    final getAllDestination = ref.watch(getAllDestinationProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final slideTop = ref.watch(slideTopProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // 🧱 เนื้อหาหลักทั้งหมด
          Column(
            children: [
              // Header
              AnimatedContainer(
                duration: Duration(milliseconds: 200),
                // height: sizeH * .1 ,
                // height: slideTop ? sizeH * .12 : 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          spacing: 10,
                          children: [
                            SelectableText(
                              'รายการรับงาน',

                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            ref.read(getAllDestinationProvider.notifier).get();
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 5,
                            children: [
                              Icon(Icons.refresh, size: 30, color: Colors.white),
                              // Icon(Icons.circle, color: !isOnline ? xColors.color2 : xColors.suc),
                              // Text(
                              //   !isOnline ? "ออฟไลน์" : "ออนไลน์",
                              //   style: Theme.of(context).textTheme.titleMedium!.copyWith(
                              //     color: !isOnline ? xColors.color2 : xColors.suc,
                              //     fontWeight: FontWeight.bold,
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: state.when(
                  data: (apiState) {
                    return getAllDestination.when(
                      data: (list) {
                        print('list-----4');
                        print(list);
                        if (list.isNotEmpty) {
                          return ListView.builder(
                            itemCount: list.length,
                            padding: EdgeInsets.symmetric(horizontal: 5),

                            // itemExtent: sizeH * .15,
                            itemBuilder: (context, i) {
                              final jobDetail = list[i];

                              return _buildOrderCard(list[i]);
                            },
                          );
                        } else {
                          return Center(
                            child: Text(
                              'ไม่มีรายการรับงาน',
                              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                color: ColorsX.color1,
                                fontWeight: FontWeight.normal,
                                height: 1,
                              ),
                            ),
                          );
                        }
                      },
                      error: (error, stackTrace) {
                        return Container(child: Text(error.toString()));
                      },
                      loading: () {
                        return Center(
                          child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: ColorsX.color1),
                        );
                      },
                    );
                  },
                  error: (error, s) {
                    return Center(child: Text(error.toString()));
                  },
                  loading: () {
                    return Center(
                      child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: ColorsX.color1),
                    );
                  },
                ),
              ),
              // List
              // Expanded(
              //   child: ListView.separated(
              //     itemCount: _orders.length,
              //     separatorBuilder: (context, index) => const Divider(
              //       indent: 30,
              //       endIndent: 30,
              //       color: Colors.black12,
              //       thickness: 0.5,
              //     ),
              //     itemBuilder: (context, index) {
              //       final order = _orders[index];
              //       final isExpanded = _selectedIndex == index;
              //
              //       return Padding(
              //         padding: const EdgeInsets.symmetric(
              //           horizontal: 16.0,
              //           vertical: 8.0,
              //         ),
              //         child: Column(
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             GestureDetector(
              //               onTap: () {
              //                 setState(() {
              //                   if (_selectedIndex == index) {
              //                     _selectedIndex = null;
              //                     _showMapIndex = null;
              //                   } else {
              //                     _selectedIndex = index;
              //                     _showMapIndex = null;
              //                   }
              //                 });
              //               },
              //               child: Row(
              //                 children: [
              //                   CircleAvatar(
              //                     backgroundColor: _getStatusColor(
              //                       order['status'],
              //                     ).withOpacity(0.2),
              //                     child: Icon(
              //                       _getStatusIcon(order['status']),
              //                       color: _getStatusColor(order['status']),
              //                     ),
              //                   ),
              //                   const SizedBox(width: 12),
              //                   Expanded(
              //                     child: Column(
              //                       crossAxisAlignment:
              //                           CrossAxisAlignment.start,
              //                       children: [
              //                         Text(
              //                           order['title'],
              //                           style: const TextStyle(
              //                             fontWeight: FontWeight.bold,
              //                             fontSize: 14,
              //                           ),
              //                         ),
              //                         const SizedBox(height: 4),
              //                         Text(
              //                           order['detail'],
              //                           style: const TextStyle(
              //                             color: Colors.grey,
              //                           ),
              //                         ),
              //                       ],
              //                     ),
              //                   ),
              //                   Column(
              //                     crossAxisAlignment: CrossAxisAlignment.end,
              //                     children: [
              //                       Row(
              //                         mainAxisSize: MainAxisSize.min,
              //                         children: [
              //                           const Icon(
              //                             Icons.date_range_outlined,
              //                             size: 18,
              //                             color: Colors.blue,
              //                           ),
              //                           const SizedBox(width: 4),
              //                           Text(order['time']),
              //                         ],
              //                       ),
              //                       const SizedBox(height: 4),
              //                       Row(
              //                         mainAxisSize: MainAxisSize.min,
              //                         children: [
              //                           Icon(
              //                             Icons.pin_drop,
              //                             size: 14,
              //                             color: Colors.grey[400],
              //                           ),
              //                           const SizedBox(width: 4),
              //                           Text(
              //                             order['distance'],
              //                             style: const TextStyle(
              //                               fontSize: 12,
              //                               color: Colors.grey,
              //                             ),
              //                           ),
              //                         ],
              //                       ),
              //                       Padding(
              //                         padding: const EdgeInsets.only(top: 1.5),
              //                         child: Icon(
              //                           isExpanded
              //                               ? Icons.arrow_drop_up
              //                               : Icons.arrow_drop_down,
              //                           size: 14,
              //                           color: Colors.grey[400],
              //                         ),
              //                       ),
              //                     ],
              //                   ),
              //                 ],
              //               ),
              //             ),
              //             if (isExpanded)
              //               _buildConformButton(
              //                 order['title'],
              //                 order['status'],
              //                 index,
              //                 order['lat'],
              //                 order['lng'],
              //               ),
              //           ],
              //         ),
              //       );
              //     },
              //   ),
              // ),
            ],
          ),
          // if (_acceptedOrders > 0)
          //   // ✅ ปุ่มลอย อยู่บนสุดเสมอ
          //   Positioned(
          //     top: 8,
          //     left: 30,
          //     child: GestureDetector(
          //       onTap: () {
          //         print("Red button pressed!");
          //         Navigator.push(
          //           context,
          //           MaterialPageRoute(builder: (context) => const driverpage()),
          //         );
          //       },
          //       child: Column(
          //         children: [
          //           Stack(
          //             clipBehavior: Clip.none,
          //             children: [
          //               Container(
          //                 width: 40,
          //                 height: 40,
          //                 decoration: BoxDecoration(
          //                   color: Colors.orange,
          //                   shape: BoxShape.circle,
          //                   boxShadow: [
          //                     BoxShadow(
          //                       color: Colors.black.withOpacity(0.3),
          //                       spreadRadius: 2,
          //                       blurRadius: 5,
          //                       offset: const Offset(0, 3),
          //                     ),
          //                   ],
          //                 ),
          //                 child: const Center(
          //                   child: Icon(Icons.local_shipping, size: 20, color: Colors.white),
          //                 ),
          //               ),
          //               Positioned(
          //                 top: -8,
          //                 right: 0,
          //                 child: Container(
          //                   padding: const EdgeInsets.all(6),
          //                   decoration: BoxDecoration(
          //                     color: Colors.red,
          //                     shape: BoxShape.circle,
          //                     border: Border.all(color: Colors.white, width: 0),
          //                   ),
          //                   child: Text(
          //                     '$_acceptedOrders',
          //                     style: const TextStyle(
          //                       color: Colors.white,
          //                       fontSize: 16,
          //                       fontWeight: FontWeight.bold,
          //                     ),
          //                   ),
          //                 ),
          //               ),
          //             ],
          //           ),
          //           Container(
          //             margin: const EdgeInsets.only(top: 6),
          //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          //             decoration: BoxDecoration(
          //               color: Colors.white,
          //               borderRadius: BorderRadius.circular(12),
          //               border: Border.all(color: Colors.orange),
          //             ),
          //             child: Text(
          //               _orderCodes.trim(),
          //               textAlign: TextAlign.center,
          //               style: const TextStyle(
          //                 fontSize: 14,
          //                 color: Colors.orange,
          //                 fontWeight: FontWeight.w500,
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> jobDetail) {
    double sizeH = MediaQuery.sizeOf(context).height;

    final setPolyLine = ref.watch(setPolyLineProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Card(
        elevation: 10,
        shadowColor: CupertinoColors.systemGrey6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.symmetric(horizontal: 5),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Row(
            spacing: 5,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(FontAwesomeIcons.locationPin, color: Colors.red, size: sizeH * .065),
                  Container(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                      jobDetail['id'].toString(),
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      spacing: 5,
                      children: [
                        Icon(Icons.account_circle, color: ColorsX.color1),
                        Text(
                          jobDetail['jobs_titles'].toString() ?? '',
                          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                            height: 1,
                            color: ColorsX.color1,
                          ),
                        ),

                        Text(
                          '(รหัส : ${jobDetail['device_id'].toString().length >= 11 ? jobDetail['device_id'].toString().substring(5, 11).toUpperCase() : jobDetail['device_id'].toString() ?? ''})',
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold, height: 1),
                        ),
                      ],
                    ),
                    Row(
                      spacing: 5,
                      children: [
                        Icon(Icons.stars_rounded, color: ColorsX.color2),
                        Row(
                          spacing: 5,
                          children: [
                            Text(
                              'คะแนน',
                              style: Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                            ),
                            Text(
                              '${NumberFormat('#,##0.00').format(jobDetail['point'] ?? 0)}',
                              style: Theme.of(
                                context,
                              ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold, color: ColorsX.color4),
                            ),
                            Text(
                              'แต้ม',
                              style: Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      spacing: 5,
                      children: [
                        Icon(Icons.currency_bitcoin, color: ColorsX.color1),

                        Row(
                          spacing: 5,
                          children: [
                            Text(
                              'จำนวนเงิน',
                              style: Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                            ),
                            Text(
                              jobDetail['price'].toString(),
                              style: Theme.of(
                                context,
                              ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold, color: ColorsX.color1),
                            ),
                            Text(
                              'บาท',
                              style: Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Row(
                    //   spacing: 5,
                    //   children: [
                    //     Icon(Icons.social_distance, color: xColors.color1),
                    //     Text(
                    //       'ระยะทาง ${NumberFormat('#,##0.00').format(jobDetail['distanceInMeters'] ?? 0)} กม.',
                    //       style: Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                    //     ),
                    //   ],
                    // ),
                    if (jobDetail['status'] == 1)
                      Row(
                        spacing: 5,
                        children: [
                          Expanded(
                            child: ref.watch(acceptJobController).isLoading
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Center(
                                      child: AspectRatio(
                                        aspectRatio: 1,
                                        child: CircularProgressIndicator.adaptive(
                                          valueColor: AlwaysStoppedAnimation<Color>(ColorsX.color1),
                                          strokeWidth: 3,
                                        ),
                                      ),
                                    ),
                                  )
                                : InkWell(
                                    onTap: ref.watch(acceptJobController).isLoading
                                        ? null
                                        : () async {
                                            print(jobDetail['status']);
                                            ref.read(jobDetailProvider.notifier).state = jobDetail;
                                            Navigator.push(
                                              context,
                                              CupertinoModalPopupRoute(
                                                barrierColor: Colors.black54.withOpacity(.5),
                                                builder: (context) {
                                                  return AlertComfirm(1);
                                                },
                                              ),
                                            ).then((value) async {
                                              print('AlertComfirm');
                                              print(value);
                                              if (value != null) {
                                                // await ref
                                                //     .read(acceptJobController.notifier)
                                                //     .sendFcmNotify(jobDetail['customer_phone']);

                                                bool save = await ref
                                                    .read(acceptJobController.notifier)
                                                    .updateLocation();
                                                print('updateLocation--------------x');
                                                // print(save);
                                                if (save) {
                                                  bool save = await ref
                                                      .read(acceptJobController.notifier)
                                                      .AcceptJob(jobDetail['device_id']);
                                                  print('AcceptJob--------------x');
                                                  // print(save);
                                                  if (save) {
                                                    ref
                                                        .read(acceptJobController.notifier)
                                                        .sendFcmNotify(
                                                          jobDetail['customer_phone'],
                                                          'แจ้งเตือนรับงาน',
                                                          'พนักงานรับงานแล้ว',
                                                        );
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(
                                                        content: Text('${jobDetail['jobs_msg']}สำเร็จ'),
                                                        backgroundColor: ColorsX.suc,
                                                      ),
                                                    );
                                                    if (!context.mounted) return;
                                                    ref.read(getAllDestinationProvider.notifier).get();
                                                  }
                                                }
                                              }
                                            });
                                          },

                                    child: Column(
                                      children: [
                                        Material(
                                          color: jobDetail['status'] == 2 ? ColorsX.color1 : Colors.green,
                                          shape: StadiumBorder(),
                                          child: Padding(
                                            padding: const EdgeInsets.all(5),
                                            child: Row(
                                              spacing: 5,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.work_outline, color: Colors.white),
                                                Text(
                                                  jobDetail['status'] == 2 ? 'ปิดงาน' : jobDetail['jobs_msg'] ?? '',
                                                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                          InkWell(
                            onTap: () async {
                              ref.read(destinationProvider.notifier).state = jobDetail;
                              Navigator.push(
                                context,
                                CupertinoModalPopupRoute(
                                  barrierColor: Colors.black54.withOpacity(.5),
                                  builder: (context) {
                                    return Home();
                                  },
                                ),
                              );
                              // var destination = ref.watch(destinationProvider);
                              // print('destination');
                              // print(destination);
                              // LatLng _destination = LatLng(destination['latitude'], destination['longitude']);
                              //
                              // if (Platform.isAndroid) {
                              //   ref
                              //       .read(mapLauncherProvider.notifier)
                              //       .launchGoogleMapsNavigator(
                              //         destinationLat: _destination.latitude,
                              //         destinationLng: _destination.longitude,
                              //       );
                              // } else {
                              //   ref.read(mapLauncherProvider.notifier).launchGoogleMapsOrAppStore();
                              // }
                              // เริ่มนำทาง
                              // if (_controller != null) {
                              //   await _controller!.setNavigationHeaderEnabled(true);
                              //   await _controller!.setNavigationFooterEnabled(true);
                              //   await _controller!.setSpeedometerEnabled(true);
                              //   await _controller!.followMyLocation(CameraPerspective.tilted);
                              //   await _controller!.setNavigationUIEnabled(true);
                              // }
                              // await GoogleMapsNavigator.startGuidance();
                              // final localStorageNotifier = ref.read(localStorageServiceProvider.notifier);
                              // localStorageNotifier.saveIsNavigator(true);
                              // await GoogleMapsNavigator.simulator
                              //     .simulateLocationsAlongExistingRouteWithOptions(
                              //   SimulationOptions(speedMultiplier: 3),
                              // );
                            },

                            child: Material(
                              color: Colors.transparent,
                              shape: StadiumBorder(side: BorderSide(color: ColorsX.color1)),
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Row(
                                  spacing: 5,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.directions, color: ColorsX.color1),
                                    Text(
                                      'เส้นทาง',
                                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                        color: ColorsX.color1,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    Row(
                      spacing: 5,
                      children: [
                        if (jobDetail['status'] != 1)
                          Expanded(
                            child: ref.watch(endJobController).isLoading
                                ? Material(
                                    color: Colors.transparent,
                                    shape: StadiumBorder(side: BorderSide(color: Colors.orange)),
                                    child: Container(
                                      padding: EdgeInsets.all(5),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          AspectRatio(
                                            aspectRatio: 1,
                                            child: CircularProgressIndicator(
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                                              strokeWidth: 3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : InkWell(
                                    onTap: ref.watch(endJobController).isLoading
                                        ? null
                                        : () async {
                                            print(jobDetail);
                                            ref.read(jobDetailProvider.notifier).state = jobDetail;
                                            Navigator.push(
                                              context,
                                              CupertinoModalPopupRoute(
                                                barrierColor: Colors.black54.withOpacity(.5),
                                                builder: (context) {
                                                  return AlertEndjob(1);
                                                },
                                              ),
                                            ).then((value) async {
                                              print(value);
                                              if (value != null) {
                                                bool save = await ref
                                                    .read(endJobController.notifier)
                                                    .saveLocation(jobDetail['device_id']);
                                                print('saveLocation--------------x');
                                                // print(save);
                                                if (save) {
                                                  bool save = await ref
                                                      .read(endJobController.notifier)
                                                      .endJob(jobDetail['device_id']);
                                                  print('endJob--------------x');
                                                  // print(save);
                                                  if (save) {
                                                    ref
                                                        .read(acceptJobController.notifier)
                                                        .sendFcmNotify(
                                                          jobDetail['customer_phone'],
                                                          'แจ้งเตือนปิดงาน',
                                                          'พนักงานปิดงานแล้ว',
                                                        );
                                                    if (!context.mounted) return;
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(
                                                        content: Text('ปิดงานสำเร็จ'),
                                                        backgroundColor: ColorsX.suc,
                                                      ),
                                                    );
                                                    ref.read(getAllDestinationProvider.notifier).get();
                                                  }
                                                }
                                              }
                                            });
                                          },
                                    child: Material(
                                      color: Colors.transparent,
                                      shape: StadiumBorder(side: BorderSide(color: ColorsX.color4)),
                                      child: Padding(
                                        padding: const EdgeInsets.all(5),
                                        child: Row(
                                          spacing: 5,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.save, color: ColorsX.color4),
                                            Text(
                                              'ปิดงาน',
                                              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                color: ColorsX.color4,
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        if (jobDetail['status'] != 1)
                          InkWell(
                            onTap: () async {
                              ref.read(destinationProvider.notifier).state = jobDetail;
                              Navigator.push(
                                context,
                                CupertinoModalPopupRoute(
                                  barrierColor: Colors.black54.withOpacity(.5),
                                  builder: (context) {
                                    return Home();
                                  },
                                ),
                              ).then((onValue) {
                                ref.read(getAllDestinationProvider.notifier).get();
                              });
                              // var destination = ref.watch(destinationProvider);
                              // print('destination');
                              // print(destination);
                              // LatLng _destination = LatLng(destination['latitude'], destination['longitude']);
                              //
                              // if (Platform.isAndroid) {
                              //   ref
                              //       .read(mapLauncherProvider.notifier)
                              //       .launchGoogleMapsNavigator(
                              //         destinationLat: _destination.latitude,
                              //         destinationLng: _destination.longitude,
                              //       );
                              // } else {
                              //   ref.read(mapLauncherProvider.notifier).launchGoogleMapsOrAppStore();
                              // }
                              // เริ่มนำทาง
                              // if (_controller != null) {
                              //   await _controller!.setNavigationHeaderEnabled(true);
                              //   await _controller!.setNavigationFooterEnabled(true);
                              //   await _controller!.setSpeedometerEnabled(true);
                              //   await _controller!.followMyLocation(CameraPerspective.tilted);
                              //   await _controller!.setNavigationUIEnabled(true);
                              // }
                              // await GoogleMapsNavigator.startGuidance();
                              // final localStorageNotifier = ref.read(localStorageServiceProvider.notifier);
                              // localStorageNotifier.saveIsNavigator(true);
                              // await GoogleMapsNavigator.simulator
                              //     .simulateLocationsAlongExistingRouteWithOptions(
                              //   SimulationOptions(speedMultiplier: 3),
                              // );
                            },

                            child: Material(
                              color: Colors.transparent,
                              shape: StadiumBorder(side: BorderSide(color: ColorsX.color1)),
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Row(
                                  spacing: 5,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.directions, color: ColorsX.color1),
                                    Text(
                                      'เส้นทาง',
                                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                        color: ColorsX.color1,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (jobDetail['status'] == 2)
                          Row(
                            spacing: 5,
                            children: [
                              InkWell(
                                onTap: () {
                                  ref.read(destinationProvider.notifier).state = jobDetail;
                                  context.push('/Chat', extra: {'name': 'test'});
                                },

                                child: Material(
                                  color: Colors.transparent,
                                  shape: CircleBorder(side: BorderSide(color: ColorsX.color1)),

                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Icon(FontAwesomeIcons.solidMessage, color: ColorsX.color1, size: 17),
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Expanded(
              //   child: Column(
              //     children: [
              //       Expanded(
              //         child: Padding(
              //           padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
              //           child: Row(
              //             // spacing: 10,
              //             children: [
              //               Stack(
              //                 alignment: Alignment.topCenter,
              //                 children: [
              //                   Icon(FontAwesomeIcons.locationPin, color: xColors.color1, size: sizeH * .065),
              //                   Container(
              //                     padding: EdgeInsets.only(top: 10),
              //                     child: Text(
              //                       jobDetail['id'].toString(),
              //                       style: Theme.of(
              //                         context,
              //                       ).textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //               Expanded(
              //                 child: Padding(
              //                   padding: const EdgeInsets.all(5),
              //                   child: SingleChildScrollView(
              //                     child: Column(
              //                       crossAxisAlignment: CrossAxisAlignment.start,
              //                       children: [
              //                         Row(
              //                           spacing: 5,
              //                           children: [
              //                             Icon(Icons.account_circle, color: xColors.color1),
              //                             Text(
              //                               jobDetail['jobs_titles'].toString() ?? '',
              //                               style: Theme.of(
              //                                 context,
              //                               ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold, height: 1),
              //                             ),
              //
              //                             Text(
              //                               '(รหัส : ${jobDetail['device_id'].toString().length >= 11 ? jobDetail['device_id'].toString().substring(5, 11) : jobDetail['device_id'].toString() ?? ''})',
              //                               style: Theme.of(
              //                                 context,
              //                               ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold, height: 1),
              //                             ),
              //                           ],
              //                         ),
              //
              //                         Row(
              //                           spacing: 5,
              //                           children: [
              //                             Icon(Icons.social_distance, color: xColors.color1),
              //                             Text(
              //                               'ระยะทาง ${NumberFormat('#,##0.00').format(jobDetail['distanceInMeters'] ?? 0)} กม.',
              //                               style: Theme.of(
              //                                 context,
              //                               ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
              //                             ),
              //                           ],
              //                         ),
              //                         // Row(
              //                         //   children: [
              //                         //     Icon(Icons.timelapse, color: Colors.amber, size: 20),
              //                         //     Text(
              //                         //       jobDetail['set_at'] ?? '',
              //                         //       style: Theme.of(context).textTheme.titleSmall!.copyWith(
              //                         //         fontWeight: FontWeight.normal,
              //                         //         height: 1,
              //                         //       ),
              //                         //     ),
              //                         //   ],
              //                         // ),
              //                         Row(
              //                           spacing: 5,
              //                           children: [
              //                             Icon(Icons.location_on, color: xColors.color1),
              //                             Text(
              //                               "${double.parse(jobDetail['latitude'].toString()).toStringAsFixed(4)}, ${double.parse(jobDetail['longitude'].toString()).toStringAsFixed(4)}",
              //                               style: Theme.of(
              //                                 context,
              //                               ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal, height: 1),
              //                             ),
              //                             setPolyLine.isLoading
              //                                 ? Material(
              //                                     color: Colors.transparent,
              //                                     shape: StadiumBorder(side: BorderSide(color: Colors.orange)),
              //                                     child: Padding(
              //                                       padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5),
              //                                       child: Stack(
              //                                         alignment: AlignmentGeometry.center,
              //                                         children: [
              //                                           // Icon(Icons.pin_drop, color: Colors.orange),
              //                                           Text(
              //                                             '       ',
              //                                             style: Theme.of(context).textTheme.titleSmall!.copyWith(
              //                                               color: Colors.orange,
              //                                               fontWeight: FontWeight.normal,
              //                                               height: 1,
              //                                             ),
              //                                           ),
              //                                           SizedBox(
              //                                             width: 10,
              //                                             height: 10,
              //                                             child: CircularProgressIndicator(
              //                                               strokeCap: StrokeCap.round,
              //                                               color: Colors.orange,
              //                                               strokeWidth: 3,
              //                                             ),
              //                                           ),
              //                                         ],
              //                                       ),
              //                                     ),
              //                                   )
              //                                 : InkWell(
              //                                     onTap: setPolyLine.isLoading
              //                                         ? null
              //                                         : () async {
              //                                             ref.read(destinationProvider.notifier).state = jobDetail;
              //                                             // var _destination = ref.watch(destinationProvider);
              //                                             // print('destination-----x2');
              //                                             // print(_destination);
              //                                             // if (_destination.isNotEmpty) {
              //                                             //   ref.read(setPolyLineProvider.notifier).getData(_controller);
              //                                             // }
              //                                           },
              //
              //                                     child: Material(
              //                                       color: Colors.transparent,
              //                                       shape: StadiumBorder(side: BorderSide(color: Colors.orange)),
              //                                       child: Padding(
              //                                         padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
              //                                         child: Row(
              //                                           mainAxisAlignment: MainAxisAlignment.center,
              //                                           children: [
              //                                             // Icon(Icons.pin_drop, color: Colors.orange),
              //                                             Text(
              //                                               'ระยะทาง',
              //                                               style: Theme.of(context).textTheme.titleSmall!.copyWith(
              //                                                 color: Colors.orange,
              //                                                 fontWeight: FontWeight.normal,
              //                                                 height: 1,
              //                                               ),
              //                                             ),
              //                                           ],
              //                                         ),
              //                                       ),
              //                                     ),
              //                                   ),
              //                           ],
              //                         ),
              //                       ],
              //                     ),
              //                   ),
              //                 ),
              //               ),
              //             ],
              //           ),
              //         ),
              //       ),
              //       Container(
              //         height: sizeH * .05,
              //         padding: EdgeInsets.all(5),
              //
              //         child: Row(
              //           spacing: 5,
              //           crossAxisAlignment: CrossAxisAlignment.end,
              //
              //           children: [
              //             if (jobDetail['status'] != 1)
              //               Expanded(
              //                 child: Column(
              //                   children: [
              //                     Expanded(
              //                       child: ref.watch(endJobController).isLoading
              //                           ? Material(
              //                               color: Colors.transparent,
              //                               shape: StadiumBorder(side: BorderSide(color: Colors.orange)),
              //                               child: Container(
              //                                 padding: EdgeInsets.all(5),
              //                                 child: Row(
              //                                   mainAxisAlignment: MainAxisAlignment.center,
              //                                   children: [
              //                                     AspectRatio(
              //                                       aspectRatio: 1,
              //                                       child: CircularProgressIndicator(
              //                                         valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
              //                                         strokeWidth: 3,
              //                                       ),
              //                                     ),
              //                                   ],
              //                                 ),
              //                               ),
              //                             )
              //                           : InkWell(
              //                               onTap: ref.watch(endJobController).isLoading
              //                                   ? null
              //                                   : () async {
              //                                       print(jobDetail);
              //                                       ref.read(jobDetailProvider.notifier).state = jobDetail;
              //                                       Navigator.push(
              //                                         context,
              //                                         CupertinoModalPopupRoute(
              //                                           barrierColor: Colors.black54.withOpacity(.5),
              //                                           builder: (context) {
              //                                             return AlertEndjob(1);
              //                                           },
              //                                         ),
              //                                       ).then((value) async {
              //                                         print(value);
              //                                         if (value != null) {
              //                                           bool save = await ref
              //                                               .read(endJobController.notifier)
              //                                               .saveLocation(jobDetail['device_id']);
              //                                           print('saveLocation--------------x');
              //                                           // print(save);
              //                                           if (save) {
              //                                             bool save = await ref
              //                                                 .read(endJobController.notifier)
              //                                                 .endJob(jobDetail['device_id']);
              //                                             print('endJob--------------x');
              //                                             // print(save);
              //                                             if (save) {
              //                                               ref.read(getAllDestinationProvider.notifier).get();
              //                                             }
              //                                           }
              //                                         }
              //                                       });
              //                                     },
              //                               child: Material(
              //                                 color: Colors.transparent,
              //                                 shape: StadiumBorder(side: BorderSide(color: xColors.color4)),
              //                                 child: Row(
              //                                   spacing: 5,
              //                                   mainAxisAlignment: MainAxisAlignment.center,
              //                                   children: [
              //                                     Icon(Icons.save, color: xColors.color4),
              //                                     Text(
              //                                       'ปิดงาน',
              //                                       style: Theme.of(context).textTheme.titleSmall!.copyWith(
              //                                         color: xColors.color4,
              //                                         fontWeight: FontWeight.normal,
              //                                       ),
              //                                     ),
              //                                   ],
              //                                 ),
              //                               ),
              //                             ),
              //                     ),
              //                   ],
              //                 ),
              //               ),
              //             if (jobDetail['status'] == 2)
              //               Column(
              //                 children: [
              //                   Expanded(
              //                     child: InkWell(
              //                       onTap: () async {
              //                         ref.read(destinationProvider.notifier).state = jobDetail;
              //                         Navigator.push(
              //                           context,
              //                           CupertinoModalPopupRoute(
              //                             barrierColor: Colors.black54.withOpacity(.5),
              //                             builder: (context) {
              //                               return AlertEndjob(1);
              //                             },
              //                           ),
              //                         );
              //                         // var destination = ref.watch(destinationProvider);
              //                         // print('destination');
              //                         // print(destination);
              //                         // LatLng _destination = LatLng(destination['latitude'], destination['longitude']);
              //                         //
              //                         // if (Platform.isAndroid) {
              //                         //   ref
              //                         //       .read(mapLauncherProvider.notifier)
              //                         //       .launchGoogleMapsNavigator(
              //                         //         destinationLat: _destination.latitude,
              //                         //         destinationLng: _destination.longitude,
              //                         //       );
              //                         // } else {
              //                         //   ref.read(mapLauncherProvider.notifier).launchGoogleMapsOrAppStore();
              //                         // }
              //                         // เริ่มนำทาง
              //                         // if (_controller != null) {
              //                         //   await _controller!.setNavigationHeaderEnabled(true);
              //                         //   await _controller!.setNavigationFooterEnabled(true);
              //                         //   await _controller!.setSpeedometerEnabled(true);
              //                         //   await _controller!.followMyLocation(CameraPerspective.tilted);
              //                         //   await _controller!.setNavigationUIEnabled(true);
              //                         // }
              //                         // await GoogleMapsNavigator.startGuidance();
              //                         // final localStorageNotifier = ref.read(localStorageServiceProvider.notifier);
              //                         // localStorageNotifier.saveIsNavigator(true);
              //                         // await GoogleMapsNavigator.simulator
              //                         //     .simulateLocationsAlongExistingRouteWithOptions(
              //                         //   SimulationOptions(speedMultiplier: 3),
              //                         // );
              //                       },
              //
              //                       child: Material(
              //                         color: Colors.transparent,
              //                         shape: StadiumBorder(side: BorderSide(color: xColors.color1)),
              //                         child: Padding(
              //                           padding: const EdgeInsets.symmetric(horizontal: 5),
              //                           child: Row(
              //                             spacing: 5,
              //                             mainAxisAlignment: MainAxisAlignment.center,
              //                             children: [
              //                               Icon(Icons.directions, color: xColors.color1),
              //                               Text(
              //                                 'นำทาง',
              //                                 style: Theme.of(context).textTheme.titleSmall!.copyWith(
              //                                   color: xColors.color1,
              //                                   fontWeight: FontWeight.normal,
              //                                 ),
              //                               ),
              //                             ],
              //                           ),
              //                         ),
              //                       ),
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //             if (jobDetail['status'] == 2)
              //               Column(
              //                 children: [
              //                   Expanded(
              //                     child: InkWell(
              //                       onTap: () {
              //                         ref.read(destinationProvider.notifier).state = jobDetail;
              //                         context.push('/Chat');
              //                       },
              //
              //                       child: Material(
              //                         color: Colors.transparent,
              //                         shape: CircleBorder(side: BorderSide(color: xColors.color1)),
              //
              //                         child: Padding(
              //                           padding: const EdgeInsets.symmetric(horizontal: 10),
              //                           child: Icon(FontAwesomeIcons.solidMessage, color: xColors.color1, size: 17),
              //                         ),
              //                       ),
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //             if (jobDetail['status'] == 1)
              //               Expanded(
              //                 child: Padding(
              //                   padding: const EdgeInsets.symmetric(horizontal: 0),
              //                   child: ref.watch(acceptJobController).isLoading
              //                       ? SizedBox(
              //                           width: 20,
              //                           height: 20,
              //                           child: Center(
              //                             child: AspectRatio(
              //                               aspectRatio: 1,
              //                               child: CircularProgressIndicator.adaptive(
              //                                 valueColor: AlwaysStoppedAnimation<Color>(xColors.color1),
              //                                 strokeWidth: 3,
              //                               ),
              //                             ),
              //                           ),
              //                         )
              //                       : InkWell(
              //                           onTap: ref.watch(acceptJobController).isLoading
              //                               ? null
              //                               : () async {
              //                                   print(jobDetail['status']);
              //                                   ref.read(jobDetailProvider.notifier).state = jobDetail;
              //                                   Navigator.push(
              //                                     context,
              //                                     CupertinoModalPopupRoute(
              //                                       barrierColor: Colors.black54.withOpacity(.5),
              //                                       builder: (context) {
              //                                         return AlertComfirm(1);
              //                                       },
              //                                     ),
              //                                   ).then((value) async {
              //                                     print(value);
              //                                     if (value != null) {
              //                                       // await ref
              //                                       //     .read(acceptJobController.notifier)
              //                                       //     .sendFcmNotify(jobDetail['customer_phone']);
              //                                       bool save = await ref
              //                                           .read(acceptJobController.notifier)
              //                                           .updateLocation();
              //                                       print('updateLocation--------------x');
              //                                       // print(save);
              //                                       if (save) {
              //                                         bool save = await ref
              //                                             .read(acceptJobController.notifier)
              //                                             .AcceptJob(jobDetail['device_id']);
              //                                         print('AcceptJob--------------x');
              //                                         // print(save);
              //                                         if (save) {
              //                                           ref
              //                                               .read(acceptJobController.notifier)
              //                                               .sendFcmNotify(jobDetail['customer_phone']);
              //                                           ref.read(getAllDestinationProvider.notifier).get();
              //                                         }
              //                                       }
              //                                     }
              //                                   });
              //                                 },
              //
              //                           child: Column(
              //                             children: [
              //                               Expanded(
              //                                 child: Material(
              //                                   color: jobDetail['status'] == 2 ? xColors.color1 : Colors.green,
              //                                   shape: StadiumBorder(),
              //                                   child: Row(
              //                                     spacing: 5,
              //                                     mainAxisAlignment: MainAxisAlignment.center,
              //                                     children: [
              //                                       Icon(Icons.work_outline, color: Colors.white),
              //                                       Text(
              //                                         jobDetail['status'] == 2 ? 'ปิดงาน' : jobDetail['jobs_msg'] ?? '',
              //                                         style: Theme.of(context).textTheme.titleMedium!.copyWith(
              //                                           color: Colors.white,
              //                                           fontWeight: FontWeight.bold,
              //                                         ),
              //                                       ),
              //                                     ],
              //                                   ),
              //                                 ),
              //                               ),
              //                             ],
              //                           ),
              //                         ),
              //                 ),
              //               ),
              //           ],
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              // if (jobDetail['status'] == 2)
              //   Container(
              //     alignment: Alignment.center,
              //     padding: EdgeInsets.all(10),
              //     decoration: BoxDecoration(
              //       color: xColors.color4,
              //       borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
              //     ),
              //
              //     child: Column(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       children: [
              //         RotatedBox(
              //           quarterTurns: 1,
              //           child: Text(
              //             jobDetail['jobs_msg'] ?? '',
              //             style: Theme.of(
              //               context,
              //             ).textTheme.titleSmall!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              // if (jobDetail['status'] == 4)
              //   Container(
              //     alignment: Alignment.center,
              //     padding: EdgeInsets.all(10),
              //     decoration: BoxDecoration(
              //       color: xColors.color2,
              //       borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
              //     ),
              //
              //     child: Column(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       children: [
              //         RotatedBox(
              //           quarterTurns: 1,
              //           child: Text(
              //             jobDetail['jobs_msg'] ?? '',
              //             style: Theme.of(
              //               context,
              //             ).textTheme.titleSmall!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
            ],
          ),
        ),
      ),
    );
  }
}
