import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:washlover_driver/page/Layouts/controller.dart';
import 'package:washlover_driver/page_route/page_route.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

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
    return PopScope(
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
        body: widget.child,
        bottomNavigationBar: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          // height: sizeH * .1 ,
          height: slideTop ? sizeH * .11 : 0,
          decoration: const BoxDecoration(
            // color: Colors.red,
            // borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            // boxShadow: [
            //   BoxShadow(
            //     color: CupertinoColors.systemGrey5,
            //     spreadRadius: 1,
            //     blurRadius: 5,
            //     offset: Offset(0, -2),
            //   ),
            // ],
          ),

          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            selectedItemColor: ColorsX.color1,
            unselectedItemColor: Colors.grey,

            // backgroundColor: ColorsX.bg,
            backgroundColor: Colors.white,
            type: BottomNavigationBarType.fixed,
            // elevation: 10,
            iconSize: sizeH * .03,
            selectedIconTheme: IconThemeData(size: sizeH * .03),
            unselectedFontSize: sizeH * .014,
            selectedFontSize: sizeH * .016,
            selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold),

            items: <BottomNavigationBarItem>[
              // BottomNavigationBarItem(icon: Icon(Icons.home), label: 'หน้าหลัก'),
              BottomNavigationBarItem(icon: Icon(Icons.fire_truck), label: 'งาน'),
              // BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'เส้นทาง'),
              BottomNavigationBarItem(icon: Icon(Icons.history), label: 'ประวัติ'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'โปรไฟล์'),
            ],
          ),
        ),
      ),
    );
  }
}
