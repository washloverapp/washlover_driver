import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:washlover_driver/page/Login/controller.dart';
import 'package:washlover_driver/page/Login/sign_login.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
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
    return Scaffold(
      // appBar: AppBar(toolbarHeight: 0, backgroundColor: Colors.transparent,),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(FocusNode());
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentGeometry.topCenter,
                  end: AlignmentGeometry.bottomCenter,
                  colors: [xColors.color1.shade400, xColors.color1],
                  stops: [0.2, 0.9],
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  // mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 10,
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

                    // Padding(
                    //   padding: const EdgeInsets.only(top: 0.0),
                    //   child: _buildMenuBar(context),
                    // ),
                    // Text(
                    //   'เข้าสู่ระบบ',
                    //   style: Theme.of(context).textTheme.headlineSmall!
                    //       .copyWith(
                    //         color: Colors.white,
                    //
                    //         fontWeight: FontWeight.bold,
                    //         height: 1,
                    //       ),
                    // ),
                    // Expanded(
                    //   flex: 2,
                    //   child: PageView(
                    //     controller: _pageController,
                    //     physics: const NeverScrollableScrollPhysics(),
                    //     onPageChanged: (int i) {
                    //       FocusScope.of(context).requestFocus(FocusNode());
                    //       ref.read(pageProvider.notifier).setPage(i);
                    //     },
                    //     children: <Widget>[
                    //       ConstrainedBox(
                    //         constraints: const BoxConstraints.expand(),
                    //         child: const sign_login(),
                    //       ),
                    //       ConstrainedBox(
                    //         constraints: const BoxConstraints.expand(),
                    //         child: const sign_register(),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    sign_login(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: xColors.color2,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            MaterialButton(
                              highlightColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 42.0,
                                vertical: 10.0,
                              ),
                              onPressed: () async {},
                              child: Row(
                                spacing: 10,
                                children: [
                                  Icon(
                                    Icons.account_circle,
                                    color: Colors.black54,
                                  ),
                                  Text(
                                    'สมัครสมาชิก (ทั่วไป)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge!
                                        .copyWith(
                                          color: Colors.black54,
                                          fontWeight: FontWeight.bold,
                                          height: 1,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: xColors.color3,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            MaterialButton(
                              highlightColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 10.0,
                              ),
                              onPressed: () async {},
                              child: Row(
                                spacing: 10,
                                children: [
                                  Icon(
                                    Icons.delivery_dining,
                                    color: xColors.color1,
                                  ),
                                  Text(
                                    'สมัครสมาชิก (คนขับรถ)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge!
                                        .copyWith(
                                          color: xColors.color1,
                                          fontWeight: FontWeight.bold,
                                          height: 1,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    // return Scaffold(
    //   body: Center(
    //     child: Stack(
    //       // alignment: Alignment.center,
    //       fit: StackFit.expand,
    //       children: [
    //         Container(
    //           decoration: BoxDecoration(
    //             gradient: LinearGradient(
    //               begin: AlignmentGeometry.topCenter,
    //               end: AlignmentGeometry.bottomCenter,
    //               colors: [xColors.color1, Colors.white],
    //               stops: [0.2, 0.9],
    //             ),
    //           ),
    //         ),
    //         // CustomPaint(
    //         //   size: Size.infinite,
    //         //   painter: SplashPainter(
    //         //       curveColor: xColors.color1.withOpacity(0.9),
    //         //   ),
    //         // ),
    //         Column(
    //           mainAxisAlignment: MainAxisAlignment.center,
    //           spacing: 10,
    //           children: [
    //             Text(
    //               'ยินดีตอนรับ',
    //               style: Theme.of(context).textTheme.headlineLarge!.copyWith(
    //                 color: Colors.white,
    //                 fontWeight: FontWeight.bold,
    //               ),
    //             ),
    //             Container(
    //               padding: EdgeInsets.all(10),
    //               decoration: ShapeDecoration(
    //                 color: Colors.white,
    //                 shape: CircleBorder(),
    //               ),
    //               child: image1,
    //             ),
    //
    //             // Text(
    //             //   'WashLover Driver',
    //             //   style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: xColors.color1, fontWeight: FontWeight.normal,),
    //             // ),
    //             // SizedBox(
    //             //   height: sizeH *.05,
    //             //   width: sizeH *.05,
    //             // ),
    //             if (!getUserData.isLoading)
    //               SizedBox(height: sizeH * .05, width: sizeH * .05),
    //             if (getUserData.isLoading)
    //               SizedBox(
    //                 height: sizeH * .05,
    //                 width: sizeH * .05,
    //                 child: CircularProgressIndicator(
    //                   strokeCap: StrokeCap.round,
    //                   color: xColors.color1,
    //                   strokeWidth: 5,
    //                 ),
    //               ),
    //           ],
    //         ),
    //       ],
    //     ),
    //   ),
    // );
  }

  Widget _buildMenuBar(BuildContext context) {
    final currentPageIndex = ref.watch(pageProvider);
    return Container(
      width: 300.0,
      height: 50.0,
      decoration: BoxDecoration(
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
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.fastLinearToSlowEaseIn,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: currentPageIndex != _pageController.initialPage
                        ? Colors.transparent
                        : xColors.color1,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(25),
                    ),
                  ),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'เข้าสู่ระบบ',
                        style: Theme.of(context).textTheme.headlineSmall!
                            .copyWith(
                              color:
                                  currentPageIndex ==
                                      _pageController.initialPage
                                  ? Colors.white
                                  : xColors.color1,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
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
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.fastLinearToSlowEaseIn,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: currentPageIndex == _pageController.initialPage
                        ? Colors.transparent
                        : xColors.color1,
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(25),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'สมัครสมาชิก',
                        style: Theme.of(context).textTheme.headlineSmall!
                            .copyWith(
                              color:
                                  currentPageIndex !=
                                      _pageController.initialPage
                                  ? Colors.white
                                  : xColors.color1,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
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
