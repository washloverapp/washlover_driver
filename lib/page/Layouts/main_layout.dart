import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:washlover_driver/page/Layouts/controller.dart';
import 'package:washlover_driver/page/home/controller.dart';
import 'package:washlover_driver/page_route/page_route.dart';
import 'package:washlover_driver/theme/custom_themes.dart';
import 'package:washlover_driver/update_app/update.dart';

class MainLayout extends ConsumerStatefulWidget {
  final Widget child;

  MainLayout({super.key, required this.child});

  @override
  _MainLayoutState createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  int _selectedIndex = 0;

  // หน้าทั้งหมดที่แสดงใน body (มีแค่ 4)
  // final List<Widget> _pages = [
  //   Home(),
  //   OrderHome(),
  //   StorageMap(),
  //   storageordermap(),
  // ];
  //
  void _onItemTapped(int index) {
    // if (index == 0) {
    //   // ไปหน้าโปรไฟล์โดยไม่เปลี่ยน index
    //   // Navigator.push(
    //   //   context,
    //   //   MaterialPageRoute(builder: (context) => account()),
    //   // );
    //   // return;
    //   context.go('/home');
    // } else
    if (index == 0) {
      context.go('/OrderHome');
    }
    // else if(index == 2){
    //   context.go('/MapMenu');
    // }
    else if (index == 1) {
      context.go('/History');
    } else if (index == 2) {
      context.go('/Account');
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await UpdateVersion().checkVersion(context);
      // final localStorage = ref.watch(localStorageServiceProvider);
      // localStorage.initialize();
      // ref.read(listProductTypeProvider.notifier).get();
      // ref.read(listLevelSweetProvider.notifier).get();
      // ref.read(listPlatformProvider.notifier).get();
      // ref.read(listProductOrderProvider.notifier).get(ref);
    });
    // _setupFCMListeners();
  }

  //
  // void _setupFCMListeners() {
  //   // A. จัดการเมื่อผู้ใช้คลิก Notification (Background)
  //   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //     print('🟡 Clicked Notification: Redirecting from Background');
  //     // เรียกใช้ GoRouter Navigation
  //     handleFCMNavigation(message);
  //   });
  //
  //   // B. จัดการเมื่อได้รับข้อความ (Foreground)
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     print('🟢 Received message while in Foreground');
  //     // โดยทั่วไป Foreground มักจะแสดง In-App Dialog/Banner แทนการ Redirect
  //     // เพื่อไม่ให้รบกวนการใช้งานปัจจุบัน
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("New Message: ${message.notification?.title}")));
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final slideTop = ref.watch(slideTopProvider);
    final getAllDestination = ref.watch(getAllDestinationProvider);
    int count = 0;
    getAllDestination.when(
      data: (data) {
        print(data);
        var list = data.where((e) => e['status'] == 1).toList();
        if (list.isNotEmpty) {
          // List x = list.first['list_notification'] ?? [];
          count = list.length;
        }
      },
      error: (error, stack) {
        return Container();
      },
      loading: () {
        return Container();
      },
    );
    print('count');
    print(count);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        //i like transaparent :-)
        systemNavigationBarColor: Colors.white,
        // navigation bar color
        statusBarIconBrightness: Brightness.dark,
        // status bar icons' color
        systemNavigationBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
      ),
      child: PopScope(
        canPop: false,
        child: Scaffold(
          // appBar: const PreferredSize(
          //   preferredSize: Size.fromHeight(80),
          //   child: Header(),
          // ),
          // body: Container(
          //   color: const Color.fromARGB(255, 8, 119, 210),
          //   child: _pages[_selectedIndex],
          // ),
          // appBar: AppBar(toolbarHeight: 0, backgroundColor: ColorsX.color1),
          // appBar: AppBar(
          //   toolbarHeight: 0,
          //   backgroundColor: Colors.transparent,
          //   systemOverlayStyle: SystemUiOverlayStyle.light,
          // ),
          body: Stack(
            children: [
              // Container(
              //   height: sizeH * .15,
              //   decoration: BoxDecoration(
              //     gradient: LinearGradient(
              //       colors: [ColorsX.color4, ColorsX.color1],
              //       begin: Alignment.centerLeft,
              //       end: Alignment.centerRight,
              //     ),
              //     // borderRadius: BorderRadius.circular(50),
              //   ),
              // ),
              // _buildHeader(),
              CustomPaint(size: Size(double.infinity, sizeH * .2), painter: HeaderPainter()),
              widget.child,
            ],
          ),
          bottomNavigationBar: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            // height: sizeH * .1 ,
            height: slideTop ? sizeH * .11 : 0,

            decoration: BoxDecoration(
              // gradient: LinearGradient(
              //   colors: [Colors.white, ColorsX.color1],
              //   begin: Alignment.centerRight,
              //   end: Alignment.centerLeft,
              // ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF454545).withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: const Color(0xFF454545).withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -1),
                  spreadRadius: 1,
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              selectedItemColor: ColorsX.color1,
              unselectedItemColor: Colors.grey,
              elevation: 10,
              backgroundColor: Colors.white,
              // backgroundColor: Colors.transparent,
              type: BottomNavigationBarType.fixed,
              // elevation: 10,
              iconSize: sizeH * .03,
              selectedIconTheme: CupertinoIconThemeData(size: sizeH * .035),
              unselectedFontSize: sizeH * .014,
              selectedFontSize: sizeH * .016,
              selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold),
              useLegacyColorScheme: true,
              unselectedIconTheme: CupertinoIconThemeData(),

              items: <BottomNavigationBarItem>[
                // BottomNavigationBarItem(icon: Icon(Icons.home), label: 'หน้าหลัก'),
                BottomNavigationBarItem(
                  icon: Badge(
                    // alignment: Alignment.topRight,
                    label: Text(count.toString()),
                    backgroundColor: count == 0 ? Colors.transparent : Color(0xFFE02121),
                    child: Icon(Icons.delivery_dining_rounded),
                  ),
                  label: 'งาน',
                ),
                // BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'เส้นทาง'),
                BottomNavigationBarItem(icon: Icon(Icons.history), label: 'ประวัติ'),
                BottomNavigationBarItem(icon: Icon(Icons.person), label: 'โปรไฟล์'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paintX = Paint()
      ..shader = LinearGradient(
        colors: [ColorsX.color1, ColorsX.color4],
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    Path pathX = Path();
    pathX.lineTo(0, size.height * .8);
    pathX.quadraticBezierTo(size.width / 2, size.height, size.width, size.height * .8);
    pathX.lineTo(size.width, 0);
    pathX.close();

    canvas.drawPath(pathX, paintX);

    Paint paint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.deepOrangeAccent, Colors.white.withOpacity(.5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height / 2))
      ..style = PaintingStyle.fill;

    Path path = Path();
    path.lineTo(0, size.height * .9);

    path.quadraticBezierTo(size.width * 0.5, size.height, size.width * 0.55, 0);

    path.close();

    // canvas.drawPath(path, paint);
    // canvas.drawPath(path, paint);

    final paint6 = Paint()
      ..shader = LinearGradient(
        colors: [Colors.deepOrangeAccent, Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path6 = Path();
    path6.lineTo(0, size.height);

    path6.quadraticBezierTo(0, size.height, size.width, size.height);

    // path.quadraticBezierTo(size.width * 0.75, size.height - 120, size.width, size.height - 80);

    path6.lineTo(size.width + (size.width / 4), 0);
    path6.close();

    // canvas.drawPath(path6, paint6);

    final paint5 = Paint()
      ..shader = LinearGradient(
        colors: [ColorsX.color5, Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path5 = Path();
    path5.lineTo(0, size.height);

    path5.quadraticBezierTo(0, size.height, size.width - (size.width / 4), size.height);

    // path.quadraticBezierTo(size.width * 0.75, size.height - 120, size.width, size.height - 80);

    path5.lineTo(size.width, 0);
    path5.close();

    // canvas.drawPath(path5, paint5);

    final paint4 = Paint()
      ..shader = LinearGradient(
        colors: [ColorsX.color1.shade400, Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path4 = Path();
    path4.lineTo(0, size.height);

    path4.quadraticBezierTo(0, size.height, size.width / 2, size.height);

    // path.quadraticBezierTo(size.width * 0.75, size.height - 120, size.width, size.height - 80);

    path4.lineTo(size.width - (size.width / 4), 0);
    path4.close();

    // canvas.drawPath(path4, paint4);

    final paint3 = Paint()
      ..shader = LinearGradient(
        colors: [ColorsX.color3, Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path3 = Path();
    path3.lineTo(0, size.height);

    path3.quadraticBezierTo(0, size.height, size.width / 4, size.height);

    // path.quadraticBezierTo(size.width * 0.75, size.height - 120, size.width, size.height - 80);

    path3.lineTo(size.width / 2, 0);
    path3.close();

    // canvas.drawPath(path3, paint3);

    final paint2 = Paint()
      ..shader = LinearGradient(
        colors: [ColorsX.color4, Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.lineTo(0, size.height);

    // path2.quadraticBezierTo(size.width * 0.25, size.height, size.width * 0.5, size.height - 60);

    // path2.quadraticBezierTo(size.width * 0.75, size.height - 120, size.width, size.height - 80);

    path2.lineTo(size.width / 4, 0);
    path2.close();

    // canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// class CustomTriangle extends CustomPainter {
//   const CustomTriangle();
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = Colors.blue
//       ..strokeWidth = 3
//       ..style = PaintingStyle.fill;
//
//     canvas.drawPath(getTrianglePath(size.width, size.height), paint);
//   }
//
//   Path getTrianglePath(double x, double y) {
//     return Path()
//       ..moveTo(0, y)
//       ..lineTo(x / 2, 0)
//       ..lineTo(x, y)
//       ..lineTo(0, y);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
