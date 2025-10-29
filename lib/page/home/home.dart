import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:washlover_driver/page/Layouts/controller.dart';
import 'package:washlover_driver/page/home/alert_comfirm.dart';
import 'package:washlover_driver/page/home/driverpage.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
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
      ref.read(apiStatusProvider.notifier).get();
      final isOnline = ref.watch(isOnlineProvider);
      if (isOnline) {
        ref.read(getLocationProvider.notifier).get();
        ref.read(getAllDestinationProvider.notifier).get();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final state = ref.watch(apiStatusProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final isOnlineNotifier = ref.watch(isOnlineProvider.notifier);
    // final positionAsyncValue = ref.watch(locationStreamProvider);
    final listMarker = ref.watch(listMarkerProvider);
    final distancesAsync = ref.watch(calculatedDistancesProvider);
    // final googleMap = ref.watch(googleMapProvider);
    final polylines = ref.read(polylinesProvider);
    final slideTop = ref.watch(slideTopProvider);
    final controller = ref.read(draggableSheetControllerProvider);
    final getLocation = ref.watch(getLocationProvider);
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: state.when(
          data: (apiState) {
            return Column(
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  // height: sizeH * .1 ,
                  height: slideTop ? sizeH * .12 : 0,
                  child: SafeArea(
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

                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                  color: Colors.black54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 5,
                            children: [
                              Icon(Icons.circle, color: !isOnline ? xColors.color2 : xColors.suc),
                              Text(
                                !isOnline ? "ออฟไลน์" : "ออนไลน์",
                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                  color: !isOnline ? xColors.color2 : xColors.suc,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: !isOnline
                            ? Container(
                                // color: Colors.grey[100], // ✅ พื้นหลังสีเทา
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
                                              color: xColors.color2,
                                            ),
                                            Text(
                                              'Offline',
                                              textAlign: TextAlign.center,
                                              style: Theme.of(context).textTheme.titleMedium!
                                                  .copyWith(
                                                    color: Colors.grey,
                                                    fontWeight: FontWeight.bold,
                                                    height: 1,
                                                  ),
                                            ),
                                          ],
                                        ),

                                        GestureDetector(
                                          onTap: () {
                                            isOnlineNotifier.state = !isOnline;
                                            if (!isOnline) {
                                              ref.read(getLocationProvider.notifier).get();
                                              ref.read(getAllDestinationProvider.notifier).get();
                                            }
                                          },
                                          child: Card(
                                            color: xColors.color2,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            elevation: 4,
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 20,
                                                vertical: 20,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    !isOnline ? "เปิดออนไลน์" : "ออนไลน์",
                                                    style: Theme.of(context).textTheme.titleMedium!
                                                        .copyWith(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.bold,
                                                          height: 1,
                                                        ),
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
                            : getLocation.when(
                                data: (Position position) {
                                  print('position---home');
                                  print(position);

                                  LatLng? userLocation = LatLng(
                                    position.latitude,
                                    position.longitude,
                                  );

                                  return GoogleMap(
                                    initialCameraPosition: CameraPosition(
                                      target: userLocation!,
                                      zoom: 12,
                                    ),
                                    markers: Set<Marker>.of(listMarker),
                                    polylines: polylines.polylines,
                                    onMapCreated: (controller) {
                                      ref.read(googleMapProvider.notifier).state = controller;
                                      // _initMarkers();
                                      print('userLocation');
                                      print(userLocation);

                                      controller.animateCamera(
                                        CameraUpdate.newLatLngZoom(userLocation!, 14.0),
                                      );
                                    },
                                    rotateGesturesEnabled: true,

                                    myLocationEnabled: true,
                                    myLocationButtonEnabled: true,
                                    zoomControlsEnabled: false,
                                  );
                                },

                                loading: () {
                                  return Center(
                                    child: CircularProgressIndicator(
                                      strokeCap: StrokeCap.round,
                                      color: xColors.color1,
                                    ),
                                  );
                                },
                                error: (error, s) {
                                  return Center(child: Text(error.toString()));
                                },
                              ),
                      ),

                      // if (isOnline)
                      if (slideTop)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,

                          child: distancesAsync.when(
                            data: (list) {
                              // print('list-----4');
                              // print(list);
                              if (list.isNotEmpty) {
                                return SizedBox(
                                  height: sizeH * .17,
                                  child: PageView.builder(
                                    controller: PageController(viewportFraction: 0.9),
                                    itemCount: list.length,

                                    itemBuilder: (_, i) {
                                      return _buildOrderCard(list[i]);
                                    },
                                  ),
                                );
                              } else {
                                return Container();
                              }
                            },
                            error: (error, stackTrace) {
                              return Container(child: Text(error.toString()));
                            },
                            loading: () {
                              return Container(child: Text(''));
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
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

                      if (!slideTop)
                        DraggableScrollableSheet(
                          controller: controller,
                          minChildSize: .1,
                          maxChildSize: .7,
                          initialChildSize: 0.15,

                          // snapSizes: const [0.25, 0.5, 0.8], // Sheet snaps to these heights
                          // snap: true,
                          builder: (BuildContext context, ScrollController scrollController) {
                            return DecoratedBox(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(20),
                                  topRight: Radius.circular(20),
                                ),
                              ),
                              child: CustomScrollView(
                                controller: scrollController,
                                slivers: [
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Text(
                                        'รับงานแล้ว',
                                        style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                          color: xColors.color1,
                                          fontWeight: FontWeight.bold,
                                          height: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SliverList.list(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: InkWell(
                                          onTap: () {
                                            ref.read(slideTopProvider.notifier).state = true;
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(15),
                                            decoration: ShapeDecoration(
                                              color: xColors.color1,
                                              shape: StadiumBorder(),
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'กดปิดงาน',
                                                  style: Theme.of(context).textTheme.titleLarge!
                                                      .copyWith(
                                                        color: Colors.white,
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
                            );
                          },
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
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> jobDetail) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final distanceKm = (jobDetail['distanceInMeters'] / 1000);
    final setPolyLine = ref.watch(setPolyLineProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Card(
        color: xColors.bg,
        elevation: 10,
        shadowColor: CupertinoColors.systemGrey6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.symmetric(horizontal: 5),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    // horizontal: 10,
                    // vertical: 10,
                  ),
                  child: Row(
                    // spacing: 10,
                    children: [
                      Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Icon(
                            FontAwesomeIcons.locationPin,
                            color: xColors.color1,
                            size: sizeH * .065,
                          ),
                          Container(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              jobDetail['id'].toString(),
                              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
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
                                children: [
                                  Text(
                                    'รหัส : ',
                                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                      fontWeight: FontWeight.bold,
                                      height: 1,
                                    ),
                                  ),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Text(
                                        jobDetail['device_id'].toString() ?? '',
                                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                          fontWeight: FontWeight.bold,
                                          height: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    'ระยะทาง ${NumberFormat('#,##0.00').format(distanceKm)} กม.',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Icon(Icons.timelapse, color: Colors.amber, size: 20),
                                  Text(
                                    jobDetail['set_at'] ?? '',
                                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                      fontWeight: FontWeight.normal,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                spacing: 0,
                                children: [
                                  Icon(Icons.location_on, color: xColors.color1, size: 18),

                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Text(
                                        "${jobDetail['latitude']}, ${jobDetail['longitude']}",
                                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                          fontWeight: FontWeight.normal,
                                          height: 1,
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
                    ],
                  ),
                ),
              ),
              Row(
                spacing: 5,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: setPolyLine.isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(xColors.color1),
                                    strokeWidth: 3,
                                  ),
                                ),
                              ),
                            )
                          : TextButton.icon(
                              onPressed: setPolyLine.isLoading
                                  ? null
                                  : () {
                                      ref.read(destinationProvider.notifier).state = jobDetail;
                                      var destination = ref.watch(destinationProvider);
                                      print('destination-----x2');
                                      print(destination);
                                      if (destination.isNotEmpty) {
                                        ref.read(setPolyLineProvider.notifier).getData();
                                      }
                                    },
                              icon: const Icon(Icons.pin_drop, color: Colors.orangeAccent),
                              label: Text(
                                'ระยะทาง',
                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                  color: xColors.color3,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.grey[100],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(color: Colors.orangeAccent),
                                ),
                              ),
                            ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: jobDetail['status'] == 4 || jobDetail['status'] == 2
                          ? TextButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.check, color: Colors.white),
                              label: Text(
                                jobDetail['status'] == 2 ? 'รับงานแล้ว' : 'ส่งแล้ว',
                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: jobDetail['status'] == 2
                                    ? xColors.color4
                                    : xColors.color2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            )
                          : ref.watch(acceptJobController).isLoading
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
                          : TextButton.icon(
                              onPressed: ref.watch(acceptJobController).isLoading
                                  ? null
                                  : () async {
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
                                            ref.read(getAllDestinationProvider.notifier).get();
                                            ref.read(slideTopProvider.notifier).state = false;
                                          }
                                        }
                                      });
                                      // print('📦 รับงาน id: ${order['id']}');
                                      // print('${order}');
                                      // var succ = await ref
                                      //     .read(acceptJobController.notifier)
                                      //     .AcceptJob(order['device_id']);

                                      // setState(() {
                                      //   _orderCodes += '#WASH${order['id'].toString().padLeft(8, '0')}\n';
                                      //   _acceptedOrders++;
                                      // });
                                    },
                              icon: const Icon(Icons.work_outline, color: Colors.white),
                              label: Text(
                                'รับงาน',
                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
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
      ),
    );
  }
}

class JobAccept extends ConsumerStatefulWidget {
  ScrollController scrollController;

  JobAccept(this.scrollController, {super.key});

  @override
  ConsumerState<JobAccept> createState() => _ListLocationState();
}

class _ListLocationState extends ConsumerState<JobAccept> {
  TextEditingController txtController = TextEditingController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _validateAndSetError();
    });
    super.initState();
  }

  @override
  void dispose() {
    txtController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final listProductCart = ref.watch(listProductCartProvider);
    // final listProductCartNotifier = ref.read(listProductCartProvider.notifier);
    double sizeH = MediaQuery.sizeOf(context).height;
    // double totalMoney = 0;
    // for (var i = 0; i < listProductCart.length; i++) {
    //   if (!listProductCart[i]['free']) {
    //     totalMoney += double.parse(listProductCart[i]['price_total'].toString());
    //   }
    //
    //   // print('totalMoney--x');
    //   // print(totalMoney);
    // }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      // The map container height is set to 75% of the screen height for the sheet effect
      child: CustomScrollView(
        // shrinkWrap: true,
        controller: widget.scrollController,

        slivers: [
          // SliverToBoxAdapter(
          //   child: Column(
          //     children: [
          //       Center(
          //         child: Container(
          //           decoration: BoxDecoration(color: xColors.color1, borderRadius: const BorderRadius.all(Radius.circular(10))),
          //           height: 4,
          //           width: sizeH * .1,
          //           margin: const EdgeInsets.symmetric(vertical: 10),
          //         ),
          //       ),
          //       Text(
          //           'ตำแหน่งบนแผนที่',
          //           style: Theme.of(context).textTheme.titleMedium!.copyWith(color: xColors.color1, fontWeight: FontWeight.bold, height: 1),
          //         ),
          //     ],
          //   ),
          //
          // ),
          SliverAppBar(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.vertical(top: Radius.circular(25)),
              side: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            backgroundColor: CupertinoColors.extraLightBackgroundGray,
            title: Text(
              'รับงานแล้ว',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: xColors.color1,
                fontWeight: FontWeight.bold,
                height: 1,
              ),
            ),
            primary: false,
            pinned: true,
            centerTitle: false,
            elevation: 10,
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(
                child: InkWell(
                  onTap: () {
                    ref.read(slideTopProvider.notifier).state = true;
                  },
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: ShapeDecoration(color: xColors.color1, shape: StadiumBorder()),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'กดปิดงาน',
                          style: Theme.of(context).textTheme.titleLarge!.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.normal,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // SliverList.list(
          //   children: [
          //     Padding(
          //       padding: const EdgeInsets.all(8.0),
          //       child: Column(spacing: 10, children: []),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }
}
