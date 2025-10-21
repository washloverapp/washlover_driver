// import 'package:hive/hive.dart';
//
// part 'location_model.g.dart';  // 👈 สำคัญ ต้องมี!
//
// @HiveType(typeId: 0)
// class LocationModel extends HiveObject {
//   @HiveField(0)
//   double latitude;
//
//   @HiveField(1)
//   double longitude;
//
//   @HiveField(2)
//   DateTime timestamp;
//
//   LocationModel({
//     required this.latitude,
//     required this.longitude,
//     required this.timestamp,
//   });
// }
//
//
// // class LocationModelAdapter extends TypeAdapter<LocationModel> {
// //   @override
// //   final int typeId = 0;
//
// //   @override
// //   LocationModel read(BinaryReader reader) {
// //     final numOfFields = reader.readByte();
// //     final fields = <int, dynamic>{
// //       for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
// //     };
// //     return LocationModel(
// //       latitude: fields[0] as double,
// //       longitude: fields[1] as double,
// //       timestamp: fields[2] as DateTime,
// //     );
// //   }
//
// //   @override
// //   void write(BinaryWriter writer, LocationModel obj) {
// //     writer
// //       ..writeByte(3)
// //       ..writeByte(0)
// //       ..write(obj.latitude)
// //       ..writeByte(1)
// //       ..write(obj.longitude)
// //       ..writeByte(2)
// //       ..write(obj.timestamp);
// //   }
//
// //   @override
// //   bool operator ==(Object other) =>
// //       identical(this, other) ||
// //       other is LocationModelAdapter &&
// //           runtimeType == other.runtimeType &&
// //           typeId == other.typeId;
//
// //   @override
// //   int get hashCode => typeId.hashCode;
// // }
