import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:washlover_driver/page/Login/controller.dart';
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

class _LoginState extends ConsumerState<Login> {
  final PageController _pageController = PageController(initialPage: 0);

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

    var page = ref.watch(pageProvider);

    return Scaffold(
      body: GestureDetector(
        onTap: () {
          // FocusScope.of(context).requestFocus(FocusNode());
        },
        child: SafeArea(
          bottom: false,
          child: Container(
          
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
                  padding: const EdgeInsets.only(top: 0.0),
                  child: _buildMenuBar(context),
                ),
                Expanded(
                  flex: 2,
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (int i) {
                      FocusScope.of(context).requestFocus(FocusNode());
                      ref.read(pageProvider.notifier).setPage(i);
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
      ),
    );
  }

  Widget _buildMenuBar(BuildContext context) {
    final currentPageIndex = ref.watch(pageProvider);
    return Container(
      width: 300.0,
      height: 50.0,
      decoration:  BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.all(Radius.circular(25.0)),
      ),
      child: CustomPaint(
        // painter: BubbleIndicatorPainter(pageController: _pageController),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: InkWell(
                onTap: () {
                  _pageController.previousPage(duration: const Duration(milliseconds: 1000),
                    curve: Curves.fastLinearToSlowEaseIn,);
                },
                child:  Container(
                  decoration: BoxDecoration(
                      color: currentPageIndex != _pageController.initialPage ? Colors.transparent: xColors.color1,
                      borderRadius:BorderRadius.horizontal(left: Radius.circular(25))
                  ),
                 
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'เข้าสู่ระบบ',
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: currentPageIndex ==_pageController.initialPage ? Colors.white : xColors.color1, fontWeight: FontWeight.bold, height: 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Container(height: 44.0, width: 1.0, color: Colors.white),
            Expanded(
              child: InkWell(

                onTap: () {
                  _pageController.nextPage(duration: const Duration(milliseconds: 1000),
                    curve: Curves.fastLinearToSlowEaseIn,);
                },
                child: Container(
                 decoration: BoxDecoration(
                   color: currentPageIndex == _pageController.initialPage ? Colors.transparent: xColors.color1,
                   borderRadius: BorderRadius.horizontal(right: Radius.circular(25))
                 ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'สมัครสมาชิก',
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: currentPageIndex != _pageController.initialPage ? Colors.white: xColors.color1, fontWeight: FontWeight.bold, height: 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


}
