import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:washlover_driver/Acount/account.dart';
import 'package:washlover_driver/Acount/comment.dart';
import 'package:washlover_driver/Layouts/main_layout.dart';
import 'package:washlover_driver/Login/login_wiget.dart';
import 'package:washlover_driver/home/ddd.dart';
import 'package:washlover_driver/models/location_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(LocationModelAdapter());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // home: MainLayout(),
      home: login_widget(),
      // home: driverpage(),
      // home: pboss(),
      //  home: MapScreen222(),
    );
  }
}
