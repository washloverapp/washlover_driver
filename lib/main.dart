import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:washlover_driver/page_route/page_route.dart';
import 'package:washlover_driver/theme/controller.dart';
import 'package:washlover_driver/theme/custom_themes.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'firebase_msg.dart';
import 'firebase_options.dart';
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseMsg.setupFlutterNotifications();
  FirebaseMsg.showFlutterNotification(message);
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  print('Handling a background message ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.transparent,
    statusBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform
  );
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onMessage.listen(_firebaseMessagingBackgroundHandler);

  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    final main = ref.watch(ThemeController);
    final appRouter = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'WashLover Driver',
      theme: CustomThemes.ThemeLight,
      themeMode: main ? ThemeMode.dark : ThemeMode.light,
      darkTheme: CustomThemes.ThemeDark,
      routerConfig: appRouter,
      themeAnimationDuration: Duration(milliseconds: 200),
      localizationsDelegates: <LocalizationsDelegate<Object>>[GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, DefaultCupertinoLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      locale: const Locale('th', 'TH'),
      supportedLocales: [Locale('en', 'US'), Locale('th', 'TH')],
      scrollBehavior: ScrollConfiguration.of(context).copyWith(dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse}),
      debugShowCheckedModeBanner: false,
    );
    // return MaterialApp(
    //   // home: MainLayout(),
    //   home: Login(),
    //   // home: driverpage(),
    //   // home: pboss(),
    //   //  home: MapScreen222(),
    // );
  }
}
