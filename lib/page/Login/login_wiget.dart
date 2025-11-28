import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:washlover_driver/page/Login/register_driver.dart';
import 'package:washlover_driver/page/Login/sign_login.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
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
      // final localStorage = ref.watch(localStorageServiceProvider);
      // localStorage.initialize();
      // ref.read(listProductTypeProvider.notifier).get();
      // ref.read(listLevelSweetProvider.notifier).get();
      // ref.read(listPlatformProvider.notifier).get();
      // ref.read(listProductOrderProvider.notifier).get(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      // appBar: AppBar(toolbarHeight: 0, backgroundColor: Colors.transparent,),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(FocusNode());
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Container(
                alignment: Alignment.center,
                child: SingleChildScrollView(
                  child: Column(
                    // mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 10,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.only(bottom: 30),
                        child: Material(
                          color: CupertinoColors.systemGrey6,
                          elevation: 10,
                          shadowColor: CupertinoColors.systemGrey6,
                          shape: CircleBorder(),
                          child: Container(
                            padding: EdgeInsets.all(10),
                            // decoration: BoxDecoration(
                            //   color: CupertinoColors.systemFill,
                            //   borderRadius: BorderRadius.circular(30),
                            // ),
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 150.0,
                              height: 150.0,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          'เข้าสู่ระบบ',
                          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            color: CupertinoColors.secondaryLabel,
                            fontWeight: FontWeight.normal,
                            height: 1,
                          ),
                        ),
                      ),
                      Padding(padding: const EdgeInsets.all(10), child: sign_login()),

                      // Expanded(child: Container()),
                      // Row(
                      //   spacing: 10,
                      //   mainAxisAlignment: MainAxisAlignment.center,
                      //   children: [
                      //     Text(
                      //       'สร้างบัญชี',
                      //       style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      //         color: CupertinoColors.secondaryLabel,
                      //         fontWeight: FontWeight.normal,
                      //         height: 1,
                      //       ),
                      //     ),
                      //     Row(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       children: [
                      //         InkWell(
                      //           onTap: () {
                      //             Navigator.push(
                      //               context,
                      //               CupertinoPageRoute(builder: (context) => RegisterDriver()),
                      //             );
                      //           },
                      //           child: Container(
                      //             decoration: BoxDecoration(
                      //               border: Border(
                      //                 bottom: BorderSide(color: xColors.color1, width: .5),
                      //               ),
                      //             ),
                      //
                      //             child: Row(
                      //               spacing: 5,
                      //               children: [
                      //                 Icon(Icons.delivery_dining, color: xColors.color1),
                      //                 Text(
                      //                   'สมัคร (คนขับรถ)',
                      //                   style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      //                     color: xColors.color1,
                      //                     fontWeight: FontWeight.bold,
                      //                     height: 1,
                      //                   ),
                      //                 ),
                      //               ],
                      //             ),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ],
                      // ),
                      SizedBox(height: 10),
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
