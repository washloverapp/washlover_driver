// lib/screens/welcome_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:washlover_driver/Layouts/main_layout.dart';

class ordernotification extends StatefulWidget {
  static const String routeName = '/welcome';

  @override
  _ordernotificationState createState() => _ordernotificationState();
}

class _ordernotificationState extends State<ordernotification> {
  int _countdown = 12000;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // รูปภาพหรือไอคอนรถบรรทุกและแผนที่
            // คุณสามารถแทนที่ด้วย AssetImage หรือ SvgPicture ได้
            Image.asset(
              'assets/images/logo.png', // แทนที่ด้วย URL รูปภาพของคุณ หรือใช้ AssetImage
              height: 160,
            ),
            SizedBox(height: 60),
            Text(
              'รายการออเดอร์ใหม่',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.normal),
            ),
            Text(
              'Washlover Driver',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 10,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.green[700],
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            SizedBox(height: 80),
            TextButton(
              onPressed: () {
                // TODO: Implement skip logic
              },
              child: RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  children: <TextSpan>[
                    TextSpan(text: 'รับออเดอร์ในอีก '),
                    TextSpan(
                      text: '$_countdown',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(text: ' วินาที'),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MainLayout()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                padding: EdgeInsets.symmetric(horizontal: 100, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                'Start',
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}