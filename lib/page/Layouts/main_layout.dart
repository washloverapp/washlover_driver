import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:washlover_driver/page/Layouts/controller.dart';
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
    if (index == 0) {
      // ไปหน้าโปรไฟล์โดยไม่เปลี่ยน index
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(builder: (context) => account()),
      // );
      // return;
      context.go('/home');
    } else if (index == 1) {
      context.go('/OrderHome');
    }
    // else if(index == 2){
    //   context.go('/MapMenu');
    // }
    else if (index == 2) {
      context.go('/StorageOrderMap');
    } else if (index == 3) {
      context.go('/Account');
    }

    setState(() {
      _selectedIndex = index;
    });
  }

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
          height: slideTop ? sizeH * .1 : 0,
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Color.fromARGB(39, 180, 180, 180),
                spreadRadius: 1,
                blurRadius: 5,
                offset: Offset(0, -2),
              ),
            ],
          ),

          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            selectedItemColor: xColors.color1,
            unselectedItemColor: Colors.grey,
            backgroundColor: Colors.white,
            type: BottomNavigationBarType.fixed,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Icons.home, size: sizeH * .035),
                label: 'หน้าหลัก',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.work, size: sizeH * .035),
                label: 'รับงาน',
              ),
              // BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'เส้นทาง'),
              BottomNavigationBarItem(
                icon: Icon(Icons.history, size: sizeH * .035),
                label: 'ประวัติ',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.info, size: sizeH * .035),
                label: 'โปรไฟล์',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
