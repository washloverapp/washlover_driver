import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:washlover_driver/page/Login/sign_login.dart';
import 'package:washlover_driver/page/Login/sign_register.dart';

import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/service/fcm_service.dart';
import 'package:washlover_driver/service/local_storage.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class Login extends ConsumerStatefulWidget {
  const Login({super.key});

  @override
  ConsumerState<Login> createState() => _LoginState();
}

class _LoginState extends ConsumerState<Login>
    with SingleTickerProviderStateMixin {
  late PageController _pageController = PageController();

  Color left = Colors.black;
  Color right = Colors.white;

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {

      ref.read(apiStatusProvider.notifier).get();
      final localStorage = ref.watch(localStorageServiceProvider);
      await localStorage.initialize();

      // ref.read(listProductTypeProvider.notifier).get();
      // ref.read(listLevelSweetProvider.notifier).get();
      // ref.read(listPlatformProvider.notifier).get();
      // ref.read(listProductOrderProvider.notifier).get(ref);



    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          // FocusScope.of(context).requestFocus(FocusNode());
        },
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration:  BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, // จุดเริ่มต้นของ gradient
              end: Alignment.bottomRight, // จุดสิ้นสุดของ gradient
              colors: <Color>[
                Color.fromARGB(255, 255, 255, 255), // สีแรก
                xColors.color1, // สีที่สอง
              ],
              stops: [0.5, 0.5],
            ),
          ),
          child: Column(
            // mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 150.0,
                  height: 150.0,
                  fit: BoxFit.contain,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: _buildMenuBar(context),
              ),
              Expanded(
                flex: 2,
                child: PageView(
                  controller: _pageController,
                  physics: const ClampingScrollPhysics(),
                  onPageChanged: (int i) {
                    FocusScope.of(context).requestFocus(FocusNode());
                    if (i == 0) {
                      setState(() {
                        right = Colors.white;
                        left = Colors.black;
                      });
                    } else if (i == 1) {
                      setState(() {
                        right = Colors.black;
                        left = Colors.white;
                      });
                    }
                  },
                  children: <Widget>[
                    ConstrainedBox(
                      constraints: const BoxConstraints.expand(),
                      child: const sign_login(),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints.expand(),
                      child: const sign_register(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuBar(BuildContext context) {
    return Container(
      width: 300.0,
      height: 50.0,
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 222, 222, 222),
        borderRadius: BorderRadius.all(Radius.circular(25.0)),
      ),
      child: CustomPaint(
        // painter: BubbleIndicatorPainter(pageController: _pageController),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            Expanded(
              child: TextButton(
                style: ButtonStyle(
                  overlayColor: MaterialStateProperty.all(
                    const Color.fromARGB(0, 185, 19, 19),
                  ),
                ),
                onPressed: _onSignInButtonPress,
                child: Text(
                  'เข้าสู่ระบบ',
                  style: TextStyle(
                    color: left,
                    fontSize: 16.0,
                    // fontFamily: 'WorkSansSemiBold',
                  ),
                ),
              ),
            ),
            Container(height: 44.0, width: 1.0, color: Colors.white),
            Expanded(
              child: TextButton(
                style: ButtonStyle(
                  overlayColor: MaterialStateProperty.all(
                    const Color.fromARGB(0, 4, 0, 0),
                  ),
                ),
                onPressed: _onSignUpButtonPress,
                child: Text(
                  'สมัครสมาชิก',
                  style: TextStyle(
                    color: right,
                    fontSize: 16.0,
                    // fontFamily: 'WorkSansSemiBold',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onSignInButtonPress() {
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.decelerate,
    );
  }

  void _onSignUpButtonPress() {
    _pageController?.animateToPage(
      1,
      duration: const Duration(milliseconds: 500),
      curve: Curves.decelerate,
    );
  }
}
