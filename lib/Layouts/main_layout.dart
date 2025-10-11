import 'package:flutter/material.dart';
import 'package:washlover_driver/Acount/account.dart';
import 'package:washlover_driver/Header/header.dart';
import 'package:washlover_driver/home/orderhome.dart';
import 'package:washlover_driver/home/home.dart';
import 'package:washlover_driver/home/storagemap.dart';
import 'package:washlover_driver/home/storageordermap.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  _MainLayoutState createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  // หน้าทั้งหมดที่แสดงใน body (มีแค่ 4)
  final List<Widget> _pages = [
    Home(),
    orderhome(),
    storagemap(),
    storageordermap(),
  ];

  void _onItemTapped(int index) {
    if (index == 4) {
      // ไปหน้าโปรไฟล์โดยไม่เปลี่ยน index
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => account()),
      );
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: Header(),
      ),
      body: Container(
        color: const Color.fromARGB(255, 8, 119, 210),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: Container(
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
          selectedItemColor: Colors.white,
          unselectedItemColor: Color.fromARGB(255, 230, 229, 229),
          backgroundColor: Colors.blue,
          type: BottomNavigationBarType.fixed,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'หน้าหลัก'),
            BottomNavigationBarItem(icon: Icon(Icons.work), label: 'รับงาน'),
            BottomNavigationBarItem(icon: Icon(Icons.map), label: 'เส้นทาง'),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'ประวัติ',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.info), label: 'โปรไฟล์'),
          ],
        ),
      ),
    );
  }
}
