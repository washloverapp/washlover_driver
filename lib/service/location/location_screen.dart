import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:washlover_driver/page/map/controller.dart';
import 'package:washlover_driver/service/location/location_provider.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  @override
  initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // await ref.read(polygonProvider.notifier).loadPolygon();
      ref.read(locationProvider.notifier).initializeLocation();
      ref.read(mapProvider.notifier).marker();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final currentLocation = ref.watch(locationProvider);
    final mapState = ref.watch(mapProvider);
    // final polygon = ref.watch(polygonProvider);
    return mapState.when(
      data: (data) {
        return currentLocation == null
            ? const Center(child: CircularProgressIndicator())
            : GoogleMap(
                // polygons: polygon.value == null ? {} : {polygon.value!},
                // scrollGesturesEnabled: true,
                // style: data.mapStyle,
                mapType: MapType.normal,
                initialCameraPosition: CameraPosition(target: currentLocation, zoom: 18.5, tilt: 0, bearing: 0),
                markers: {
                  Marker(
                    alpha: 1,
                    icon: data.markerIcon ?? BitmapDescriptor.defaultMarker,
                    markerId: const MarkerId('currentLocation'),
                    position: currentLocation,
                  ),
                },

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
  }
}

class MarkerWidget extends ConsumerWidget {
  const MarkerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CircleAvatar(
      // backgroundColor: xColors.color1,
      backgroundImage: AssetImage('assets/image/logo.jpg'),
      radius: 25,
      child: Icon(Icons.account_circle, color: ColorsX.color4),
    );
  }
}
