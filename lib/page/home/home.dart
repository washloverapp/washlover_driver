import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' hide MapType, CameraPosition, LatLng, InfoWindow;
import 'package:google_navigation_flutter/google_navigation_flutter.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:washlover_driver/page/Layouts/controller.dart';
import 'package:washlover_driver/page/home/alert_comfirm.dart';
import 'package:washlover_driver/page/home/alert_endJob.dart';
import 'package:washlover_driver/page/home/navigator_map.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/service/fcm_service.dart';
import 'package:washlover_driver/service/local_storage.dart';
import 'package:washlover_driver/theme/custom_themes.dart';
import 'dart:io' show Platform;
import 'controller.dart'; // ถ้าคุณใช้ map style

class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  @override
  ConsumerState createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  GoogleNavigationViewController? _controller;

  void _listenToEvents() {
    // เหตุการณ์เมื่อผู้ใช้เบี่ยงออกจากเส้นทาง
    GoogleMapsNavigator.setOnReroutingListener(() {
      print('กำลังคำนวณเส้นทางใหม่...');
    });

    // เหตุการณ์เมื่อถึงจุดหมาย
    GoogleMapsNavigator.setOnArrivalListener((event) async {
      print('setOnArrivalListener');
      print('ถึงจุดหมาย');
      print(event.waypoint.title);

      GoogleMapsNavigator.stopGuidance();
      GoogleMapsNavigator.simulator.pauseSimulation();
    });

    // เหตุการณ์ข้อมูลการนำทางแบบเรียลไทม์ (ระยะทาง, คำแนะนำ)
    GoogleMapsNavigator.setNavInfoListener((info) async {
      print('setNavInfoListener');
      print(info.navInfo.distanceToCurrentStepMeters);
      print(info.navInfo.currentStep?.fullInstructions);
      var x = await GoogleMapsNavigator.getCurrentTimeAndDistance();
      print(x.distance);
      print(x.time);
    });
  }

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
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(apiStatusProvider.notifier).get();

      // final isOnline = ref.watch(isOnlineProvider);
      // if (isOnline) {
      //   print('isOnline-x');
      //   ref.read(getAllDestinationProvider.notifier).get();
      // }
      _listenToEvents();
      await _initializeNavigation();
      // await ref.read(locationProvider.notifier).getCurrentLocation();
      final location = ref.watch(locationProvider);
      print('locationProvider');
      print(location.isLoading);
      print(location.address);
      if (location.address != null) {
        // await ref.read(getAllDestinationProvider.notifier).get();
        // print('_controller------21');
        // final getAllDestination = ref.watch(getAllDestinationProvider);
        // if (getAllDestination.value!.isNotEmpty) {
        //   print('_controller------22');
        //   // print(_controller);
        //   ref.read(setPolyLineProvider.notifier).getData(_controller);
        // }

        ref.read(setPolyLineProvider.notifier).getData(_controller);
      }
      // var _destination = ref.watch(destinationProvider);
      // print('destination-----x2');
      // print(_destination);
      // if (_destination.isNotEmpty) {
      //   ref.read(setPolyLineProvider.notifier).getData(_controller);
      // }
    });
  }

  @override
  Future<void> dispose() async {
    if (await GoogleMapsNavigator.isInitialized()) {
      GoogleMapsNavigator.cleanup();
    }
    GoogleMapsNavigator.clearDestinations();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final state = ref.watch(apiStatusProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final isOnlineNotifier = ref.read(isOnlineProvider.notifier);
    // final positionAsyncValue = ref.watch(locationStreamProvider);
    // final listMarker = ref.watch(listMarkerProvider);
    // final distancesAsync = ref.watch(calculatedDistancesProvider);
    // final googleMap = ref.watch(googleMapProvider);
    // final polylines = ref.read(polylinesProvider);
    final slideTop = ref.watch(slideTopProvider);
    final controller = ref.read(draggableSheetControllerProvider);
    final getAllDestination = ref.watch(getAllDestinationProvider);

    final location = ref.watch(locationProvider);

    final listDistanceLimit = ref.watch(listDistanceLimitProvider);
    final destination = ref.watch(destinationProvider);
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              children: [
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
                          InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            child: Material(
                              color: CupertinoColors.systemGrey6,
                              elevation: 1,
                              // shadowColor: CupertinoColors.systemGrey6,
                              shape: CircleBorder(),
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Center(
                                  child: Icon(
                                    Icons.chevron_left,
                                    color: CupertinoColors.secondaryLabel,
                                    size: sizeH * .03,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     // Navigator.push(context, MaterialPageRoute(builder: (context) => NavigationPage()));
                          //   },
                          //   child: Row(
                          //     spacing: 10,
                          //     children: [
                          //       Image.asset('assets/icons/app_icon.png', height: 40),
                          //       Text(
                          //         'คุณ ทดสอบ',
                          //
                          //         style: Theme.of(
                          //           context,
                          //         ).textTheme.titleMedium!.copyWith(color: Colors.black54, fontWeight: FontWeight.bold),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          // Row(
                          //   mainAxisSize: MainAxisSize.min,
                          //   spacing: 5,
                          //   children: [
                          //     Icon(Icons.circle, color: !isOnline ? xColors.color2 : xColors.suc),
                          //     Text(
                          //       !isOnline ? "ออฟไลน์" : "ออนไลน์",
                          //       style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          //         color: !isOnline ? xColors.color2 : xColors.suc,
                          //         fontWeight: FontWeight.bold,
                          //       ),
                          //     ),
                          //   ],
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: state.when(
                    data: (apiState) {
                      return Stack(
                        children: [
                          Positioned.fill(
                            child:
                                // !isOnline
                                //     ? Container(
                                //         // color: Colors.grey[100], // ✅ พื้นหลังสีเทา
                                //         child: Center(
                                //           child: Padding(
                                //             padding: const EdgeInsets.all(32.0),
                                //             child: Column(
                                //               mainAxisAlignment: MainAxisAlignment.spaceAround,
                                //               children: <Widget>[
                                //                 Column(
                                //                   spacing: 10,
                                //                   children: [
                                //                     Icon(
                                //                       Icons.mobile_off_rounded, // ไอคอนปลั๊ก
                                //                       size: 100,
                                //                       color: xColors.color2,
                                //                     ),
                                //                     Text(
                                //                       'Offline',
                                //                       textAlign: TextAlign.center,
                                //                       style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                //                         color: Colors.grey,
                                //                         fontWeight: FontWeight.bold,
                                //                         height: 1,
                                //                       ),
                                //                     ),
                                //                   ],
                                //                 ),
                                //                 location.isLoading
                                //                     ? Text(
                                //                         location.message,
                                //                         style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                //                           color: xColors.color1,
                                //                           fontWeight: FontWeight.normal,
                                //                         ),
                                //                       )
                                //                     : location.address == null
                                //                     ? Container()
                                //                     : Column(
                                //                         children: [
                                //                           Text(
                                //                             'ตำแหน่งของคุณ',
                                //                             style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                //                               color: Colors.grey,
                                //                               fontWeight: FontWeight.normal,
                                //                             ),
                                //                           ),
                                //                           Text(
                                //                             location.address!,
                                //                             textAlign: TextAlign.center,
                                //                             style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                //                               color: xColors.color1,
                                //                               fontWeight: FontWeight.normal,
                                //                             ),
                                //                           ),
                                //                         ],
                                //                       ),
                                //                 location.isLoading
                                //                     ? CircularProgressIndicator(
                                //                         strokeCap: StrokeCap.round,
                                //                         color: xColors.color1,
                                //                         strokeWidth: 5,
                                //                       )
                                //                     : location.address == null
                                //                     ? Container()
                                //                     : GestureDetector(
                                //                         onTap: () async {
                                //                           // final localStorage = ref.watch(localStorageServiceProvider);
                                //                           // final token = localStorage.tokenMobile;
                                //                           // print('sendNotification');
                                //                           // print(token);
                                //                           // ref.read(sendNotifyController.notifier).sendNotify(token);
                                //                           isOnlineNotifier.state = !isOnline;
                                //                           ref.read(getAllDestinationProvider.notifier).get();
                                //                         },
                                //                         child: Card(
                                //                           color: xColors.color2,
                                //                           shape: RoundedRectangleBorder(
                                //                             borderRadius: BorderRadius.circular(12),
                                //                           ),
                                //                           elevation: 4,
                                //                           child: Padding(
                                //                             padding: const EdgeInsets.symmetric(
                                //                               horizontal: 20,
                                //                               vertical: 20,
                                //                             ),
                                //                             child: Row(
                                //                               mainAxisSize: MainAxisSize.min,
                                //                               children: [
                                //                                 Text(
                                //                                   !isOnline ? "เปิดออนไลน์" : "ออนไลน์",
                                //                                   style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                //                                     color: Colors.white,
                                //                                     fontWeight: FontWeight.bold,
                                //                                     height: 1,
                                //                                   ),
                                //                                 ),
                                //                               ],
                                //                             ),
                                //                           ),
                                //                         ),
                                //                       ),
                                //                 const Text(
                                //                   'สถานะของคุณออฟไลน์ "กรุณาเปิดออนไลน์" \'เปิดเมนูเพื่อให้สถานะออนไลน์จึงสามารถเห็นรายการเรียกซักจากลูกค้าได้',
                                //                   textAlign: TextAlign.center,
                                //                   style: TextStyle(fontSize: 16, color: Colors.grey),
                                //                 ),
                                //               ],
                                //             ),
                                //           ),
                                //         ),
                                //       )
                                //     :
                                location.isLoading
                                ? Center(
                                    child: CircularProgressIndicator(
                                      strokeCap: StrokeCap.round,
                                      color: xColors.color1,
                                      strokeWidth: 5,
                                    ),
                                  )
                                : location.address == null
                                ? Container()
                                : GoogleMapsNavigationView(
                                    onViewCreated: (GoogleNavigationViewController controller) {
                                      _controller = controller;
                                      _controller?.setMyLocationEnabled(true);
                                      _controller?.setNavigationHeaderEnabled(true);
                                      _controller?.setNavigationUIEnabled(true);
                                      _controller?.followMyLocation(CameraPerspective.topDownHeadingUp, zoomLevel: 17);
                                      _controller?.setRecenterButtonEnabled(true);
                                      _controller?.setNavigationTripProgressBarEnabled(true);
                                      _controller?.setReportIncidentButtonEnabled(false);
                                    },

                                    initialNavigationUIEnabledPreference: NavigationUIEnabledPreference.disabled,
                                    // initialRotateGesturesEnabled: true,
                                    // initialCompassEnabled: true,
                                    // initialScrollGesturesEnabled: true,
                                    initialMapType: MapType.satellite,

                                    initialMapToolbarEnabled: true,
                                    // initialScrollGesturesEnabledDuringRotateOrZoom: true,
                                    initialCameraPosition: CameraPosition(
                                      target: LatLng(
                                        latitude: location.position!.latitude,
                                        longitude: location.position!.longitude,
                                      ),
                                      zoom: 17,
                                    ),

                                    // initialZoomGesturesEnabled: true,
                                    // initialZoomControlsEnabled: true,
                                    initialTiltGesturesEnabled: true,
                                  ),
                            // GoogleMap(
                            //         initialCameraPosition: CameraPosition(
                            //           target: LatLng(location.position!.latitude, location.position!.longitude),
                            //           zoom: 12,
                            //         ),
                            //         markers: Set<Marker>.of(listMarker),
                            //         polylines: polylines.polylines,
                            //         onMapCreated: (controller) {
                            //           ref.read(googleMapProvider.notifier).state = controller;
                            //           // _initMarkers();
                            //
                            //           controller.animateCamera(
                            //             CameraUpdate.newLatLngZoom(
                            //               LatLng(location.position!.latitude, location.position!.longitude)!,
                            //               14.0,
                            //             ),
                            //           );
                            //         },
                            //         rotateGesturesEnabled: true,
                            //
                            //         myLocationEnabled: true,
                            //         myLocationButtonEnabled: true,
                            //         zoomControlsEnabled: false,
                            //       ),
                          ),
                          // if (isOnline)
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Column(
                                  spacing: 10,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    for (int i = 0; i < listDistanceLimit.length; i++)
                                      InkWell(
                                        onTap: () {
                                          ref.read(distanceLimitProvider.notifier).state = double.parse(
                                            listDistanceLimit[i]['value'].toString(),
                                          );
                                          ref.read(getAllDestinationProvider.notifier).get();
                                        },
                                        child: Material(
                                          color: ref.watch(distanceLimitProvider) == listDistanceLimit[i]['value']
                                              ? xColors.color1
                                              : Colors.white,
                                          elevation: 10,
                                          shadowColor: CupertinoColors.systemGrey6,
                                          shape: CircleBorder(),
                                          child: Padding(
                                            padding: const EdgeInsets.all(20),
                                            child: Text(
                                              '${NumberFormat('#,###').format(listDistanceLimit[i]['value'])} กม.',
                                              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                color: ref.watch(distanceLimitProvider) == listDistanceLimit[i]['value']
                                                    ? Colors.white
                                                    : xColors.color1,
                                                fontWeight: FontWeight.bold,
                                                height: 1,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                    error: (error, s) {
                      return Center(child: Text(error.toString()));
                    },
                    loading: () {
                      return Center(
                        child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: xColors.color1),
                      );
                    },
                  ),
                ),

                AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  // height: sizeH * .1 ,
                  height:
                      !getAllDestination.isLoading && getAllDestination.hasValue && getAllDestination.value!.isNotEmpty
                      ? sizeH * .15
                      : 0,
                ),
              ],
            ),
            // if (isOnline)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,

              // child: getAllDestination.when(
              //   data: (list) {
              //     // print('list-----4');
              //     // print(list);
              //     if (list.isNotEmpty) {
              //       return SizedBox(
              //         height: sizeH * .15,
              //         child: PageView.builder(
              //           scrollDirection: Axis.horizontal,
              //           controller: PageController(
              //             viewportFraction: 1,
              //             initialPage: ref.watch(destinationIndexProvider),
              //           ),
              //
              //           itemCount: list.length,
              //           onPageChanged: (value) async {
              //             ref.read(destinationIndexProvider.notifier).state = value;
              //             ref.read(destinationProvider.notifier).state = list[value];
              //             var _destination = ref.watch(destinationProvider);
              //
              //             if (_destination.isNotEmpty) {
              //               ref.read(setPolyLineProvider.notifier).getData(_controller);
              //             }
              //           },
              //
              //           itemBuilder: (_, i) {
              //             return _buildOrderCard(destination);
              //           },
              //         ),
              //       );
              //     } else {
              //       return Container();
              //     }
              //   },
              //   error: (error, stackTrace) {
              //     return Container(child: Text(error.toString()));
              //   },
              //   loading: () {
              //     return Container(
              //       // height: sizeH * .17,
              //       padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
              //       child: Material(
              //         color: xColors.bg,
              //         elevation: 10,
              //         shadowColor: CupertinoColors.systemGrey6,
              //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              //
              //         child: Padding(
              //           padding: const EdgeInsets.all(8.0),
              //           child: Row(
              //             spacing: 10,
              //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //             children: [
              //               Text(
              //                 'กำลังคำนวนระยะทาง ในรัศมี ${NumberFormat('#,###').format(ref.watch(distanceLimitProvider))} กม.',
              //                 style: Theme.of(context).textTheme.titleMedium!.copyWith(
              //                   color: xColors.color1,
              //                   fontWeight: FontWeight.normal,
              //                   height: 1,
              //                 ),
              //               ),
              //               CircularProgressIndicator(
              //                 strokeCap: StrokeCap.round,
              //                 color: xColors.color1,
              //                 strokeWidth: 10,
              //               ),
              //             ],
              //           ),
              //         ),
              //       ),
              //     );
              //   },
              // ),
              child: SizedBox(height: sizeH * .15, child: _buildOrderCard(destination)),
            ),
          ],
        ),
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
          padding: const EdgeInsets.all(0),
          child: Row(
            spacing: 5,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                        child: Row(
                          // spacing: 10,
                          children: [
                            Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                Icon(FontAwesomeIcons.locationPin, color: xColors.color1, size: sizeH * .065),
                                Container(
                                  padding: EdgeInsets.only(top: 10),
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
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        spacing: 5,
                                        children: [
                                          Icon(Icons.account_circle, color: xColors.color1),
                                          Text(
                                            jobDetail['jobs_titles'].toString() ?? '',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold, height: 1),
                                          ),

                                          Text(
                                            '(รหัส : ${jobDetail['device_id'].toString().length >= 11 ? jobDetail['device_id'].toString().substring(5, 11) : jobDetail['device_id'].toString() ?? ''})',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold, height: 1),
                                          ),
                                        ],
                                      ),

                                      Row(
                                        spacing: 5,
                                        children: [
                                          Icon(Icons.social_distance, color: xColors.color1),
                                          Text(
                                            'ระยะทาง ${NumberFormat('#,##0.00').format(jobDetail['distanceInMeters'] ?? 0)} กม.',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                          ),
                                        ],
                                      ),
                                      // Row(
                                      //   children: [
                                      //     Icon(Icons.timelapse, color: Colors.amber, size: 20),
                                      //     Text(
                                      //       jobDetail['set_at'] ?? '',
                                      //       style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                      //         fontWeight: FontWeight.normal,
                                      //         height: 1,
                                      //       ),
                                      //     ),
                                      //   ],
                                      // ),
                                      Row(
                                        spacing: 5,
                                        children: [
                                          Icon(Icons.location_on, color: xColors.color1),
                                          Text(
                                            "${double.parse(jobDetail['latitude'].toString()).toStringAsFixed(4)}, ${double.parse(jobDetail['longitude'].toString()).toStringAsFixed(4)}",
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal, height: 1),
                                          ),
                                          setPolyLine.isLoading
                                              ? Material(
                                                  color: Colors.transparent,
                                                  shape: StadiumBorder(side: BorderSide(color: Colors.orange)),
                                                  child: Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5),
                                                    child: Stack(
                                                      alignment: AlignmentGeometry.center,
                                                      children: [
                                                        // Icon(Icons.pin_drop, color: Colors.orange),
                                                        Text(
                                                          '       ',
                                                          style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                            color: Colors.orange,
                                                            fontWeight: FontWeight.normal,
                                                            height: 1,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          width: 10,
                                                          height: 10,
                                                          child: CircularProgressIndicator(
                                                            strokeCap: StrokeCap.round,
                                                            color: Colors.orange,
                                                            strokeWidth: 3,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                )
                                              : InkWell(
                                                  onTap: setPolyLine.isLoading
                                                      ? null
                                                      : () async {
                                                          ref.read(destinationProvider.notifier).state = jobDetail;
                                                          var _destination = ref.watch(destinationProvider);
                                                          print('destination-----x2');
                                                          print(_destination);
                                                          if (_destination.isNotEmpty) {
                                                            ref.read(setPolyLineProvider.notifier).getData(_controller);
                                                          }
                                                        },

                                                  child: Material(
                                                    color: Colors.transparent,
                                                    shape: StadiumBorder(side: BorderSide(color: Colors.orange)),
                                                    child: Padding(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          // Icon(Icons.pin_drop, color: Colors.orange),
                                                          Text(
                                                            'ระยะทาง',
                                                            style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                              color: Colors.orange,
                                                              fontWeight: FontWeight.normal,
                                                              height: 1,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      height: sizeH * .05,
                      padding: EdgeInsets.all(5),

                      child: Row(
                        spacing: 5,
                        crossAxisAlignment: CrossAxisAlignment.end,

                        children: [
                          if (jobDetail['status'] != 1)
                            Expanded(
                              child: Column(
                                children: [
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
                                                            ref.read(getAllDestinationProvider.notifier).get();
                                                          }
                                                        }
                                                      }
                                                    });
                                                  },
                                            child: Material(
                                              color: Colors.transparent,
                                              shape: StadiumBorder(side: BorderSide(color: xColors.color4)),
                                              child: Row(
                                                spacing: 5,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.save, color: xColors.color4),
                                                  Text(
                                                    'ปิดงาน',
                                                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                      color: xColors.color4,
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
                            ),
                          if (jobDetail['status'] == 2)
                            Column(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      ref.read(destinationProvider.notifier).state = jobDetail;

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
                                      if (_controller != null) {
                                        await _controller!.setNavigationHeaderEnabled(true);
                                        await _controller!.setNavigationFooterEnabled(true);
                                        await _controller!.setSpeedometerEnabled(true);
                                        await _controller!.followMyLocation(CameraPerspective.tilted);
                                        await _controller!.setNavigationUIEnabled(true);
                                      }
                                      await GoogleMapsNavigator.startGuidance();
                                      final localStorageNotifier = ref.read(localStorageServiceProvider.notifier);
                                      localStorageNotifier.saveIsNavigator(true);
                                      await GoogleMapsNavigator.simulator
                                          .simulateLocationsAlongExistingRouteWithOptions(
                                            SimulationOptions(speedMultiplier: 3),
                                          );
                                    },

                                    child: Material(
                                      color: Colors.transparent,
                                      shape: StadiumBorder(side: BorderSide(color: xColors.color1)),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 5),
                                        child: Row(
                                          spacing: 5,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.assistant_navigation, color: xColors.color1),
                                            Text(
                                              'เริ่มนำทาง',
                                              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                color: xColors.color1,
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (jobDetail['status'] == 2)
                            Column(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      ref.read(destinationProvider.notifier).state = jobDetail;
                                      context.push('/Chat');
                                    },

                                    child: Material(
                                      color: Colors.transparent,
                                      shape: CircleBorder(side: BorderSide(color: xColors.color1)),

                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        child: Icon(FontAwesomeIcons.solidMessage, color: xColors.color1, size: 17),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (jobDetail['status'] == 1)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 0),
                                child: ref.watch(acceptJobController).isLoading
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: Center(
                                          child: AspectRatio(
                                            aspectRatio: 1,
                                            child: CircularProgressIndicator.adaptive(
                                              valueColor: AlwaysStoppedAnimation<Color>(xColors.color1),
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
                                                            .sendFcmNotify(jobDetail['customer_phone']);
                                                        ref.read(getAllDestinationProvider.notifier).get();
                                                      }
                                                    }
                                                  }
                                                });
                                              },

                                        child: Column(
                                          children: [
                                            Expanded(
                                              child: Material(
                                                color: jobDetail['status'] == 2 ? xColors.color1 : Colors.green,
                                                shape: StadiumBorder(),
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
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (jobDetail['status'] == 2)
                Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: xColors.color4,
                    borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
                  ),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RotatedBox(
                        quarterTurns: 1,
                        child: Text(
                          jobDetail['jobs_msg'] ?? '',
                          style: Theme.of(
                            context,
                          ).textTheme.titleSmall!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              if (jobDetail['status'] == 4)
                Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: xColors.color2,
                    borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
                  ),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RotatedBox(
                        quarterTurns: 1,
                        child: Text(
                          jobDetail['jobs_msg'] ?? '',
                          style: Theme.of(
                            context,
                          ).textTheme.titleSmall!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
