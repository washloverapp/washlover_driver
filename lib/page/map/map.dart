import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:washlover_driver/page/Layouts/controller.dart';
import 'package:washlover_driver/page/map/list_location.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/service/location/location_provider.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

import 'controller.dart';

class MapMenu extends ConsumerStatefulWidget {
  const MapMenu({super.key});

  @override
  ConsumerState<MapMenu> createState() => _MapMenuState();
}

class _MapMenuState extends ConsumerState<MapMenu> {
  final dio = Dio();

  TrackingScrollController tk = TrackingScrollController();

  _onScroll() {
    // var _opacity = ref.watch(opacity.notifier).state;

    // if (tk.offset > 0) {
    //   // print('----------2');
    //   ref.read(isStickyOnTopProvider.notifier).state = false;
    //
    //   // setState(() {});
    // } else {
    //   // print('----------1');
    //
    //   ref.read(isStickyOnTopProvider.notifier).state = true;
    //   // setState(() {});
    // }
    if (tk.position.userScrollDirection == ScrollDirection.reverse) {
      // print('scrolled down');
      ref.read(slideTopProvider.notifier).state = false;
      //the setState function
    } else if (tk.position.userScrollDirection == ScrollDirection.forward) {
      // print('scrolled up');
      ref.read(slideTopProvider.notifier).state = true;
      //setState function
    }
  }

  String _formatSize(double size) {
    return (size * 100).toStringAsFixed(1);
  }

  @override
  initState() {
    super.initState();
    tk.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(apiStatusProvider.notifier).get();

      // ref.read(listProductTypeProvider.notifier).get();
      // ref.read(listLevelSweetProvider.notifier).get();
      // ref.read(listPlatformProvider.notifier).get();
      // ref.read(listProductOrderProvider.notifier).get(ref);
      ref.read(locationProvider.notifier).initializeLocation();
      ref.read(mapProvider.notifier).marker();
      ref.read(getMarkerProvider.notifier).get();
    });
  }

  Set<Marker> _markers = {};

  void _addMarker(LatLng tappedPoint) {
    final String markerIdVal = 'marker_id_${_markers.length}';
    final MarkerId markerId = MarkerId(markerIdVal);

    final Marker marker = Marker(
      markerId: markerId,
      position: tappedPoint,
      infoWindow: InfoWindow(
        title: 'New Marker',
        snippet: 'Lat: ${tappedPoint.latitude.toStringAsFixed(3)}, Lng: ${tappedPoint.longitude.toStringAsFixed(3)}',
      ),
    );

    setState(() {
      _markers.add(marker);
    });
  }

  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    double sizeW = MediaQuery.sizeOf(context).width;
    var state = ref.watch(apiStatusProvider);
    final slideTop = ref.watch(slideTopProvider);
    final currentLocation = ref.watch(locationProvider);
    final mapState = ref.watch(mapProvider);
    final markers = ref.watch(markerProvider).markers;
    final markerNotifier = ref.read(markerProvider.notifier);

    final currentSize = ref.watch(sheetSizeProvider);
    final listMarker = ref.watch(listMarkerProvider);

    // READ the controller instance
    final controller = ref.read(draggableSheetControllerProvider);
    return PopScope(
      canPop: false,
      child: Scaffold(
        // extendBody: true,
        // backgroundColor: CupertinoColors.lightBackgroundGray,
        // appBar: slideTop ? AppBar(toolbarHeight: 0, backgroundColor: xColors.color1) : null,
        body: Stack(
          children: [
            // AnimatedContainer(
            //   duration: Duration(milliseconds: 200),
            //   // height: sizeH * .1 ,
            //   height: slideTop ? sizeH * .115 : 0,
            //   color: Colors.white,
            //     padding: EdgeInsets.symmetric(horizontal: 20,vertical: 20),
            //   child: Row(
            //     crossAxisAlignment: CrossAxisAlignment.end,
            //
            //     children: [
            //       // InkWell(
            //       //   onTap: () {
            //       //     Navigator.of(context).pop();
            //       //   },
            //       //   child: Container(
            //       //     padding: EdgeInsets.all(sizeH * .02),
            //       //     decoration: BoxDecoration(
            //       //       borderRadius: BorderRadius.circular(10),
            //       //       // border: Border.all(color: xColors.color2,),
            //       //     ),
            //       //     child: Transform.flip(
            //       //       // flipX: true,
            //       //       child: Icon(Icons.arrow_back, color: Colors.white),
            //       //     ),
            //       //   ),
            //       // ),
            //
            //       Text(
            //         'แจ้งเตือน',
            //         style: Theme.of(context).textTheme.titleLarge!.copyWith(color: xColors.color1, fontWeight: FontWeight.bold, height: 1),
            //       ),
            //     ],
            //   ),
            // ),
            Column(
              children: [
                Expanded(
                  child: state.when(
                    data: (userData) {
                      // print('userData');
                      // print(userData);
                      if (userData) {
                        // print('userData-1');
                        return mapState.when(
                          data: (data) {
                            return currentLocation == null
                                ? const Center(child: CircularProgressIndicator())
                                : GoogleMap(
                                    // polygons: polygon.value == null ? {} : {polygon.value!},
                                    // scrollGesturesEnabled: true,
                                    // style: data.mapStyle,
                                    // markers: Set<Marker>.of(
                                    //   [
                                    //     Marker(
                                    //       markerId: MarkerId('1'),
                                    //
                                    //       position: LatLng(16.429714983754874,102.84084163606167),
                                    //       infoWindow: InfoWindow(
                                    //         title: 'Wash Lover a',
                                    //
                                    //       ),
                                    //
                                    //     ), Marker(
                                    //     markerId: MarkerId('11'),
                                    //
                                    //       position: LatLng(16.440498425653473,102.82421328127384),
                                    //       infoWindow: InfoWindow(
                                    //         title: 'Wash Lover a',
                                    //
                                    //       ),
                                    //
                                    //     ), Marker(
                                    //     markerId: MarkerId('12'),
                                    //
                                    //       position: LatLng(16.461994383102013,102.83157929778099),
                                    //       infoWindow: InfoWindow(
                                    //         title: 'Wash Lover a',
                                    //
                                    //       ),
                                    //
                                    //     ),
                                    //
                                    //   ]
                                    // ),
                                    mapType: MapType.normal,
                                    initialCameraPosition: CameraPosition(
                                      target: currentLocation,
                                      zoom: 13.5,
                                      tilt: 10,
                                      bearing: 10,
                                    ),
                                    markers: Set<Marker>.of(listMarker),
                                    onTap: (argument) {
                                      print(argument.latitude);
                                      print(argument.longitude);
                                      // markerNotifier.addMarker(argument);
                                    },
                                    zoomControlsEnabled: false,
                                    myLocationButtonEnabled: false,
                                    myLocationEnabled: true,
                                    // myLocationButtonEnabled: true,
                                    // scrollGesturesEnabled: false,
                                    // zoomGesturesEnabled: false,
                                    // zoomControlsEnabled: false,
                                    // myLocationEnabled: false,
                                    // myLocationButtonEnabled: false,
                                    // tiltGesturesEnabled: false,
                                    // rotateGesturesEnabled: false,
                                    onMapCreated: (GoogleMapController controller) =>
                                        ref.read(mapProvider.notifier).setController(controller),
                                  );
                          },
                          loading: () {
                            return const Center(child: CircularProgressIndicator()); // แสดงขณะโหลด
                          },
                          error: (error, stackTrace) {
                            return Center(child: Text('Error: $error')); // แสดงข้อผิดพลาด
                          },
                        );
                      } else {
                        return Center(
                          child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: ColorsX.color1),
                        );
                      }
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
                AnimatedContainer(
                  curve: Curves.fastEaseInToSlowEaseOut,
                  duration: Duration(milliseconds: 200),
                  height: (sizeH * .1),
                ),
              ],
            ),
            DraggableScrollableSheet(
              controller: controller,
              minChildSize: .2,
              maxChildSize: .5,
              initialChildSize: 0.2,

              // snapSizes: const [0.25, 0.5, 0.8], // Sheet snaps to these heights
              // snap: true,
              builder: (BuildContext context, scrollController) {
                // double currentOffset = scrollController.offset;
                // print('currentOffset');
                // print(currentOffset);

                return ListLocation(scrollController);
              },
            ),
          ],
        ),
      ),
    );
  }
}
