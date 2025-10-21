
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:location/location.dart';
import 'package:washlover_driver/service/location/location_provider.dart';
import 'package:washlover_driver/service/location/location_screen.dart';

import 'package:widget_to_marker/widget_to_marker.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class MapNotifier extends StateNotifier<AsyncValue<MapState>> {
  MapNotifier(this.ref) : super(AsyncValue.data(MapState())) {
    loadMapStyle();
  }
  final Ref ref;
  /// Load the custom map style from assets
  Future<void> loadMapStyle() async {
    state = const AsyncValue.loading();
    try {
      final style = await rootBundle.loadString('assets/map_style.json');
      state = AsyncValue.data(state.value?.copyWith(mapStyle: style) ?? MapState(mapStyle: style));
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void setController(GoogleMapController controller) {
    final currentState = state.value ?? MapState();
    state = AsyncValue.data(currentState.copyWith(controller: controller));
    if (currentState.controller != null) {
      // _startLocationTracking();
    }
  }

  Future<void> marker() async {
    try {
      // final user = ref.read(localStorageServiceProvider).userLoginData;
      var icon = await MarkerWidget().toBitmapDescriptor();

      // Safely update the state
      final currentState = state.value ?? MapState();
      state = AsyncValue.data(currentState.copyWith(markerIcon: icon));
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

// void _startLocationTracking() {
//   Geolocator.getPositionStream().listen((Position position) {
//     if (!mounted) return;
//     if (ref.read(closeMapProvider)) {
//       return;
//     }
//     final cameraUpdate = CameraUpdate.newLatLng(
//       LatLng(position.latitude, position.longitude),
//     );
//     state.value?.controller?.animateCamera(cameraUpdate);
//   });
// }
}

class MapState {
  final GoogleMapController? controller;
  final String? mapStyle;
  final BitmapDescriptor? markerIcon;

  MapState({this.controller, this.mapStyle, this.markerIcon});

  MapState copyWith({
    GoogleMapController? controller,
    String? mapStyle,
    BitmapDescriptor? markerIcon,
  }) {
    return MapState(
      controller: controller ?? this.controller,
      mapStyle: mapStyle ?? this.mapStyle,
      markerIcon: markerIcon ?? this.markerIcon,
    );
  }
}

final mapProvider = StateNotifierProvider<MapNotifier,AsyncValue<MapState>>((ref) {
  return MapNotifier(ref);
});


// State Class
class MapMarkers {
  final Set<Marker> markers;

  MapMarkers({required this.markers});

  // Simple copyWith method for immutability
  MapMarkers copyWith({Set<Marker>? markers}) {
    return MapMarkers(
      markers: markers ?? this.markers,
    );
  }
}
class MarkerNotifier extends StateNotifier<MapMarkers> {
  MarkerNotifier() : super(MapMarkers(markers: {}));

  Future<void> addMarker(LatLng tappedPoint) async {
    // 1. Generate a unique ID for the new marker
    final String markerIdVal = 'marker_id_${state.markers.length}';
    final MarkerId markerId = MarkerId(markerIdVal);


    // 2. Create the new Marker
    var icon = await MarkerWidget().toBitmapDescriptor();
    final Marker newMarker = Marker(
      markerId: markerId,
      icon: icon,
      position: tappedPoint,
      infoWindow: InfoWindow(
        title: 'Tapped Location',
        snippet: 'Lat: ${tappedPoint.latitude.toStringAsFixed(4)}',
      ),
    );

    // 3. Create a new Set with the added marker
    final updatedMarkers = Set<Marker>.from(state.markers)..add(newMarker);

    // 4. Update the state immutably
    state = state.copyWith(markers: updatedMarkers);
  }
}

// Global Provider Instance
final markerProvider = StateNotifierProvider<MarkerNotifier, MapMarkers>(
      (ref) => MarkerNotifier(),
);

class ListMarkerTypeNotifier extends StateNotifier<AsyncValue<void>> {
  ListMarkerTypeNotifier(this.ref) : super(AsyncValue.data(null));
  final Ref ref;

  Future<void> get() async {
    var currentLocation =  ref.watch(currentLocationProvider);
    // print('QuestionNotifier --- 1');
    state = AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      String _formatAddress(Placemark p) {
        // Collect non-empty/non-null parts in desired Thai format order (specifics vary)
        final parts = [
          p.street,
          p.subLocality, // ตำบล / แขวง
          // p.locality,    // อำเภอ / เขต
          // p.administrativeArea, // จังหวัด
          // p.postalCode,
          // p.country
        ].where((part) => part != null && part.isNotEmpty).toList();

        // Join parts with comma and space
        return parts.join('\n');
      }
      try {
        // var res = await Supabase.instance.client.from('material_type').select();
        // final dio = Dio();
        // String path = '${apiUrl}api/get_material_type';
        // // print(path);
        // final resApi = await dio.post(path);
        // // print(resApi.data);
        // List<dynamic> res = resApi.data['data'];
        // // ref.read(listMaterialDefaultProvider.notifier).state = res;
        // // ref.read(ref.read(productProvider).listProductType.notifier).state  =  res;
        // for (var x in res) {
        //   x['textSearch'] = TextEditingController(text: '');
        // }

        // print(res);

        // for(var x in res){
        //
        // }
        List<LatLng> listLat = [
        LatLng(16.429714983754874,102.84084163606167),
        LatLng(16.440498425653473,102.82421328127384),
        LatLng(16.461994383102013,102.83157929778099),
          // {16.606944409891696,102.95426286756992},
          // {16.607097023089015,102.95353297144175},
          // {16.60779615062833,102.95399967581034},

        ];


        List<Marker> listMarker = [];
        List<dynamic> listLocation = [];
        for(int i = 0; i < listLat.length;i++){

          List<Placemark> placemarks = await placemarkFromCoordinates(
            listLat[i].latitude,
            listLat[i].longitude,

            // localeIdentifier: 'th_TH',
          );
          Placemark place = placemarks.first;
          String formattedAddress = _formatAddress(place);
          final String markerIdVal = 'marker_id_${i}';
          final MarkerId markerId = MarkerId(markerIdVal);
          // 2. Create the new Marker
          var icon = await MarkerWidget().toBitmapDescriptor();
          final Marker newMarker = Marker(
            markerId: markerId,
            icon: icon,
            position: listLat[i],
            infoWindow: InfoWindow(
              title: 'Wash Lover ${i+1}',
              snippet: formattedAddress,
            ),

          );
          listMarker.add(newMarker);

          print('listMarker---------x');

            var Distance = await calculateDistanceInMeters(currentLocation.latitude,currentLocation.longitude,listLat[i].latitude,listLat[i].longitude);
            print(Distance);
          listLocation.add(
              {
                'name': 'Wash Lover ${i+1}',
                'distance': Distance,
                'latitude': listLat[i].latitude,
                'longitude': listLat[i].longitude,
              });

        }
        ref.read(listLocationProvider.notifier).state = listLocation;
        ref.read(listMarkerProvider.notifier).state = listMarker;

        state = const AsyncValue.data(null);

      } catch (e,s) {
        // print('error : $e');
        state = AsyncValue.error(e,s);
        rethrow;
      }
    });

  }


}

final getMarkerProvider = StateNotifierProvider<ListMarkerTypeNotifier, AsyncValue<void>>((ref) => ListMarkerTypeNotifier(ref));

final listLocationProvider = StateProvider<List<dynamic>>((ref) => []);
final listMarkerProvider = StateProvider<List<Marker>>((ref) => []);

final sheetSizeProvider = StateProvider<double>((ref) => 0.2); // Start at initial size

// Manages the lifecycle of the DraggableScrollableController.
final draggableSheetControllerProvider = Provider<DraggableScrollableController>((ref) {
  final controller = DraggableScrollableController();

  // Clean up the controller when the provider is disposed (no longer watched).
  ref.onDispose(() => controller.dispose());

  // Add listener when the controller is first created/read
  WidgetsBinding.instance.addPostFrameCallback((_) {
    // Add a listener to update the sheetSizeProvider whenever the size changes.
    controller.addListener(() {
      // Use ref.read to set the state, avoiding rebuilding the whole widget tree

      ref.read(sheetSizeProvider.notifier).state = controller.size ;
    });
  });

  return controller;
});

Future<double> calculateDistanceInMeters(
    double startLat, double startLon, double endLat, double endLon) async {
  double distanceInMeters = Geolocator.distanceBetween(
    startLat,
    startLon,
    endLat,
    endLon,
  );
  return distanceInMeters / 1000;
}