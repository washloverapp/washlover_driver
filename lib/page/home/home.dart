import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

// import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_navigation_flutter/google_navigation_flutter.dart';
import 'package:intl/intl.dart';
import 'package:map_launcher/map_launcher.dart' as map_launcher;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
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
      if (!context.mounted) return;
      GoogleMapsNavigator.stopGuidance();
      GoogleMapsNavigator.simulator.pauseSimulation();
    });

    // เหตุการณ์ข้อมูลการนำทางแบบเรียลไทม์ (ระยะทาง, คำแนะนำ)
    GoogleMapsNavigator.setNavInfoListener((info) async {
      if (!context.mounted) return;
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
    if (!mounted) return;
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
        await Future.delayed(const Duration(milliseconds: 500));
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
    GoogleMapsNavigator.cleanup();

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
                // AnimatedContainer(
                //   duration: Duration(milliseconds: 200),
                //   // height: sizeH * .1 ,
                //   // height: slideTop ? sizeH * .12 : 0,
                //   child: SafeArea(
                //     bottom: false,
                //     child: Padding(
                //       padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                //       child: Row(
                //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //         children: [
                //           InkWell(
                //             onTap: () {
                //               Navigator.of(context).pop();
                //             },
                //             child: Material(
                //               color: CupertinoColors.systemGrey6,
                //               elevation: 1,
                //               // shadowColor: CupertinoColors.systemGrey6,
                //               shape: CircleBorder(),
                //               child: Padding(
                //                 padding: const EdgeInsets.all(5),
                //                 child: Center(
                //                   child: Icon(
                //                     Icons.chevron_left,
                //                     color: CupertinoColors.secondaryLabel,
                //                     size: sizeH * .03,
                //                   ),
                //                 ),
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ),
                // ),
                Expanded(
                  flex: 4,
                  child: state.when(
                    data: (apiState) {
                      return location.isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                strokeCap: StrokeCap.round,
                                color: ColorsX.color1,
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
                                zoom: 15,
                              ),

                              // initialZoomGesturesEnabled: true,
                              // initialZoomControlsEnabled: true,
                              initialTiltGesturesEnabled: true,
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

                Expanded(flex: 1, child: _buildOrderCard(destination)),
              ],
            ),
            Positioned(
              top: 0,
              child: AnimatedContainer(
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
                            final isNavigatorNotifier = ref.read(isNavigatorProvider.notifier);
                            isNavigatorNotifier.state = false;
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
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // if (isOnline)
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> jobDetail) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final isNavigatorNotifier = ref.read(isNavigatorProvider.notifier);
    final isNavigator = ref.watch(isNavigatorProvider);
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                      child: Row(
                        // spacing: 10,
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
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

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
                                            '(รหัส : ${jobDetail['device_id'].toString().length >= 11 ? jobDetail['device_id'].toString().substring(5, 11) : jobDetail['device_id'].toString() ?? ''})',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold, height: 1),
                                          ),
                                        ],
                                      ),

                                      if (jobDetail['status'] == 1)
                                        Row(
                                          spacing: 5,
                                          children: [
                                            Icon(Icons.social_distance, color: ColorsX.color1),

                                            setPolyLine.isLoading
                                                ? Material(
                                                    color: Colors.transparent,
                                                    shape: StadiumBorder(side: BorderSide(color: Colors.orange)),
                                                    child: Padding(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 15.0,
                                                        vertical: 5,
                                                      ),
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
                                                              ref
                                                                  .read(setPolyLineProvider.notifier)
                                                                  .getData(_controller);
                                                            }
                                                          },

                                                    child: Material(
                                                      color: Colors.transparent,
                                                      shape: StadiumBorder(side: BorderSide(color: Colors.orange)),
                                                      child: Padding(
                                                        padding: const EdgeInsets.symmetric(
                                                          horizontal: 8.0,
                                                          vertical: 5,
                                                        ),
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

                                  Row(
                                    spacing: 5,
                                    children: [
                                      Icon(Icons.stars_rounded, color: ColorsX.color2),
                                      Row(
                                        spacing: 5,
                                        children: [
                                          Text(
                                            'คะแนน',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                          ),
                                          Text(
                                            '${NumberFormat('#,##0.00').format(jobDetail['point'] ?? 0)}',
                                            style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: ColorsX.color4,
                                            ),
                                          ),
                                          Text(
                                            'แต้ม',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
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
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                          ),
                                          Text(
                                            jobDetail['price'].toString(),
                                            style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: ColorsX.color1,
                                            ),
                                          ),
                                          Text(
                                            'บาท',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
                                                      print('AlertEndjob');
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
                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                              SnackBar(
                                                                content: Text('ปิดงานสำเร็จ'),
                                                                backgroundColor: ColorsX.suc,
                                                              ),
                                                            );
                                                            Navigator.of(context).pop();
                                                          }
                                                        }
                                                      }
                                                    });
                                                  },
                                            child: Material(
                                              color: Colors.transparent,
                                              shape: StadiumBorder(side: BorderSide(color: ColorsX.color4)),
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

                                      print('isNavigator');
                                      print(jobDetail);
                                      print(isNavigator);
                                      if (isNavigator) {
                                        await GoogleMapsNavigator.stopGuidance();
                                        isNavigatorNotifier.state = false;
                                        ref.read(setPolyLineProvider.notifier).getData(_controller);
                                      } else {
                                        if (_controller != null) {
                                          await _controller!.setNavigationHeaderEnabled(true);
                                          await _controller!.setNavigationFooterEnabled(true);
                                          await _controller!.setSpeedometerEnabled(true);
                                          await _controller!.followMyLocation(CameraPerspective.tilted);
                                          await _controller!.setNavigationUIEnabled(true);
                                        }
                                        if (Platform.isIOS) {
                                          await map_launcher.MapLauncher.showDirections(
                                            mapType: map_launcher.MapType.apple,

                                            destination: map_launcher.Coords(
                                              jobDetail['latitude'],
                                              jobDetail['longitude'],
                                            ),
                                            destinationTitle: 'จุดที่ ${jobDetail['id'].toString()}',
                                            directionsMode: map_launcher.DirectionsMode.driving,
                                          );
                                          // var urlAppleMaps =
                                          //     'https://maps.apple.com/?q=${jobDetail['latitude']},${jobDetail['longitude']}';
                                          //
                                          // if (await canLaunch(urlAppleMaps)) {
                                          //   await launch(urlAppleMaps);
                                          //   isNavigatorNotifier.state = true;
                                          // } else {
                                          //   throw 'Could not launch $urlAppleMaps';
                                          // }
                                          isNavigatorNotifier.state = true;
                                          // return;
                                        } else {
                                          await GoogleMapsNavigator.startGuidance();
                                          isNavigatorNotifier.state = true;
                                        }
                                      }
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

                                      // await GoogleMapsNavigator.simulator
                                      //     .simulateLocationsAlongExistingRouteWithOptions(
                                      //       SimulationOptions(speedMultiplier: 3),
                                      //     );
                                    },

                                    child: Material(
                                      color: Colors.transparent,
                                      shape: StadiumBorder(side: BorderSide(color: ColorsX.color1)),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 5),
                                        child: Row(
                                          spacing: 5,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.assistant_navigation, color: ColorsX.color1),
                                            Text(
                                              isNavigator ? 'หยุดนำทาง' : 'เริ่มนำทาง',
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
                                      shape: CircleBorder(side: BorderSide(color: ColorsX.color1)),

                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        child: Icon(FontAwesomeIcons.solidMessage, color: ColorsX.color1, size: 17),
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
                                                  print('value--------we');
                                                  print(value);

                                                  if (value != null) {
                                                    // await ref
                                                    //     .read(acceptJobController.notifier)
                                                    //     .sendFcmNotify(jobDetail['customer_phone']);
                                                    bool save = await ref
                                                        .read(acceptJobController.notifier)
                                                        .updateLocation();
                                                    print('updateLocation--------------x');
                                                    print(save);
                                                    if (save) {
                                                      bool save = await ref
                                                          .read(acceptJobController.notifier)
                                                          .AcceptJob(jobDetail['device_id']);
                                                      print('AcceptJob--------------x');
                                                      print(save);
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
                                                        jobDetail['status'] = 2;
                                                        setState(() {});
                                                      }
                                                    }
                                                  }
                                                });
                                              },

                                        child: Column(
                                          children: [
                                            Expanded(
                                              child: Material(
                                                color: jobDetail['status'] == 2 ? ColorsX.color1 : Colors.green,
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
                    color: ColorsX.color4,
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
                    color: ColorsX.color2,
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
