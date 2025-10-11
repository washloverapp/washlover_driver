import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import 'package:washlover_driver/models/location_model.dart';

class LocationService {
  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // เก็บทุกๆ 10 เมตร
      ),
    );
  }

  static Future<void> savePosition(Position pos) async {
    final box = await Hive.openBox<LocationModel>('locations');
    final loc = LocationModel(
      latitude: pos.latitude,
      longitude: pos.longitude,
      timestamp: DateTime.now(),
    );
    await box.add(loc);
  }

  static Future<List<LocationModel>> getSavedLocations() async {
    final box = await Hive.openBox<LocationModel>('locations');
    return box.values.toList();
  }
}
