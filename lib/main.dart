import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:washlover_driver/page/home/controller.dart';
import 'package:washlover_driver/page_route/page_route.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/service/local_storage.dart';
import 'package:washlover_driver/theme/controller.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

import 'firebase_msg.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  // SystemChrome.setSystemUIOverlayStyle(
  //   SystemUiOverlayStyle(
  //     systemNavigationBarColor: Colors.transparent,
  //     statusBarColor: Colors.transparent,
  //     systemNavigationBarDividerColor: Colors.transparent,
  //     statusBarIconBrightness: Brightness.dark,
  //     systemNavigationBarIconBrightness: Brightness.dark,
  //     statusBarBrightness: Brightness.dark,
  //   ),
  // );
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );
  // 2. จัดการข้อความเริ่มต้น (Terminated)
  // ต้องจัดการใน main() ก่อน runApp() เพื่อให้ไม่พลาดการนำทาง
  RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    // ใช้ Future.delayed เพื่อให้ GoRouter มีเวลา Initialize ก่อน
    Future.delayed(Duration.zero, () {
      print('🟡 คลิก Notification: นำทางจาก Background ด้วย GoRouter --- runApp()');
      handleFCMNavigation(initialMessage);
    });
  }
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  
  Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await FirebaseMsg.setupFlutterNotifications();
    FirebaseMsg.showFlutterNotification(message);
    // If you're going to use other Firebase services in the background, such as Firestore,
    // make sure you call `initializeApp` before using other Firebase services.
    print('Handling a background message ${message.messageId}');
    print('Handling a background message ${message.data}');
    if (mounted) {
      ref.read(getAllDestinationProvider.notifier).get();
    }
  }

  @override
  void initState() {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_firebaseMessagingBackgroundHandler);
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(apiStatus).getEndpoint();
      ref.read(apiStatusProvider.notifier).get();

      var token = await FirebaseMessaging.instance.getToken();
      print('token-get');
      print(token);
      final localStorageNotifier = ref.read(localStorageServiceProvider.notifier);
      localStorageNotifier.saveTokenMobile(token!);
      // localStorageNotifier.getTokenMobile();

      // ref.read(listProductTypeProvider.notifier).get();
      // ref.read(listLevelSweetProvider.notifier).get();
      // ref.read(listPlatformProvider.notifier).get();
      // ref.read(listProductOrderProvider.notifier).get(ref);
      // ตั้งค่า Listener สำหรับการคลิก Notification ขณะแอปฯ อยู่ใน Background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('🟡 คลิก Notification: นำทางจาก Background ด้วย GoRouter -- MyApp');
        handleFCMNavigation(message);
      });
    });
  }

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
      localizationsDelegates: <LocalizationsDelegate<Object>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: const Locale('th', 'TH'),
      supportedLocales: [Locale('en', 'US'), Locale('th', 'TH')],
      scrollBehavior: ScrollConfiguration.of(
        context,
      ).copyWith(dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse}),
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
