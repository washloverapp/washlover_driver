// กำหนด GoRouter สำหรับจัดการเส้นทาง
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:washlover_driver/page/Acount/account.dart';
import 'package:washlover_driver/page/Layouts/main_layout.dart';
import 'package:washlover_driver/page/Login/login_wiget.dart';
import 'package:washlover_driver/page/chat/chat_screen.dart';
import 'package:washlover_driver/page/history/history.dart';
import 'package:washlover_driver/page/home/home.dart';
import 'package:washlover_driver/page/home/orderhome.dart';
import 'package:washlover_driver/page/home/storageordermap.dart';
import 'package:washlover_driver/page/map/map.dart';
import 'package:washlover_driver/page_route/controller.dart';
import 'package:washlover_driver/page_route/splashScreen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

// --- 2. ฟังก์ชันจัดการ Navigation ด้วย GoRouter ---
void handleFCMNavigation(RemoteMessage message) {
  final Map<String, dynamic> payload = message.data;
  print(payload);
  final String? path = payload['screen'];

  if (path == null) {
    print('❌ Data Payload ไม่มี Path/route สำหรับ GoRouter');
    return;
  }

  // แปลง data payload ทั้งหมดให้เป็น Query Parameters
  // Ex: /productDetail?id=P1001&category=watches
  final Uri uri = Uri(
    path: path,
    queryParameters: {
      for (final entry in payload.entries)
        if (entry.key != 'path') entry.key: entry.value.toString(),
    },
  );

  final String targetPath = uri.toString();
  print('✅ GoRouter Redirecting to: $targetPath');

  // สั่งนำทางโดยใช้ Global Key
  _rootNavigatorKey.currentContext?.go(targetPath);
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final getUserData = ref.watch(getUserDataProvider);
  // final userData = auth;

  String page = '/splash';

  getUserData.when(
    data: (UserData) {
      // return page = '/home';
      if (UserData.isNotEmpty) {
        return page = '/home';
      } else {
        return page = '/Login';
      }
    },
    error: (error, s) {
      return page = '/splash';
    },
    loading: () {
      return page = '/splash';
    },
  );
  return GoRouter(
    initialLocation: page, // เส้นทางเริ่มต้นเมื่อเปิดแอป
    navigatorKey: _rootNavigatorKey,
    routes: [
      GoRoute(
        path: '/splash',

        pageBuilder: (context, state) {
          return NoTransitionPage(child: SplashScreen());
        },
        routes: [],
      ),
      // กำหนดเส้นทางสำหรับหน้า Contact พร้อมแอนิเมชัน Scale Transition
      GoRoute(
        path: '/Login',

        pageBuilder: (context, state) {
          return NoTransitionPage(child: Login());
          return CustomTransitionPage(
            key: state.pageKey,
            child: Login(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              // สร้าง Scale Transition
              return SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0.0, 1.0), // End at center
                  end: Offset.zero, // Start from right
                ).animate(animation),
                child: child,
              );
            },
          );
        },
        routes: [],
      ),
      GoRoute(
        path: '/Chat',

        pageBuilder: (context, state) {
          // return NoTransitionPage(child: Chat());
          return CustomTransitionPage(
            key: state.pageKey,
            child: ChatScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              // สร้าง Scale Transition
              return SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0.0, 1.0), // End at center
                  end: Offset.zero, // Start from right
                ).animate(animation),
                child: child,
              );
            },
          );
        },
        routes: [],
      ),
      // GoRoute(
      //   path: '/InputOtp',
      //
      //   pageBuilder: (context, state) {
      //     return CustomTransitionPage<void>(
      //       key: state.pageKey,
      //       child: InputOtp(),
      //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
      //         // Your custom transition logic here
      //         return FadeTransition(opacity: animation, child: child);
      //       },
      //       transitionDuration: const Duration(milliseconds: 300), // Optional: customize duration
      //     );
      //   },
      //   routes: [
      //
      //   ],
      // ),
      ShellRoute(
        // navigatorKey: _shellNavigatorKey,
        // navigatorKey: _shellNavigatorKey,
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return MainLayout(child: child);
        },

        routes: [
          // GoRoute(
          //   path: '/home',
          //   builder: (BuildContext context, GoRouterState state) {
          //     return  HomePage(child: Container(),);
          //   },
          // ),
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) {
              return NoTransitionPage(key: state.pageKey, child: Home());
              return CustomTransitionPage(
                key: state.pageKey,
                child: Home(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  // สร้าง Scale Transition
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0.0, 1.0), // End at center
                      end: Offset.zero, // Start from right
                    ).animate(animation),
                    child: child,
                  );
                },
              );
            },
            routes: [],
          ),

          GoRoute(
            path: '/OrderHome',

            pageBuilder: (context, state) {
              return NoTransitionPage(key: state.pageKey, child: OrderHome());
            },
          ),
          GoRoute(
            path: '/MapMenu',

            pageBuilder: (context, state) {
              return NoTransitionPage(key: state.pageKey, child: MapMenu());
            },
          ),
          GoRoute(
            path: '/StorageOrderMap',

            pageBuilder: (context, state) {
              return NoTransitionPage(key: state.pageKey, child: storageordermap());
            },
          ),
          GoRoute(
            path: '/History',

            pageBuilder: (context, state) {
              return NoTransitionPage(key: state.pageKey, child: History());
            },
          ),
          GoRoute(
            path: '/Account',

            pageBuilder: (context, state) {
              return NoTransitionPage(key: state.pageKey, child: account());
            },
          ),
          // GoRoute(
          //   path: '/ReportOrderAll',
          //
          //   pageBuilder: (context, state) {
          //     return CustomTransitionPage(
          //       key: state.pageKey,
          //       child: const ReportOrderAll(),
          //       fullscreenDialog: true,
          //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
          //         // สร้าง Scale Transition
          //         // return CupertinoPageTransition(
          //         //   linearTransition: true,
          //         //   secondaryRouteAnimation: secondaryAnimation,
          //         //   primaryRouteAnimation: animation,
          //         //   child: child,
          //         //
          //         // );
          //         return SlideTransition(
          //           position: Tween<Offset>(
          //             begin: Offset(0.0, 1.0), // End at center
          //             end:  Offset.zero , // Start from right
          //           ).animate(animation),
          //           child: child,
          //         );
          //       },
          //     );
          //   },
          // ),
          // GoRoute(
          //   path: '/MaterialReport',
          //
          //   pageBuilder: (context, state) {
          //     return CustomTransitionPage(
          //       key: state.pageKey,
          //       child: const MaterialReport(),
          //       fullscreenDialog: true,
          //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
          //         // สร้าง Scale Transition
          //         // return CupertinoPageTransition(
          //         //   linearTransition: true,
          //         //   secondaryRouteAnimation: secondaryAnimation,
          //         //   primaryRouteAnimation: animation,
          //         //   child: child,
          //         //
          //         // );
          //         return SlideTransition(
          //           position: Tween<Offset>(
          //             begin: Offset(0.0, 1.0), // End at center
          //             end:  Offset.zero , // Start from right
          //           ).animate(animation),
          //           child: child,
          //         );
          //       },
          //     );
          //   },
          // ),
        ],
      ),
    ],
  );
});
// class page_route {
//   static final GoRouter router = GoRouter(
//     initialLocation: '/Login', // เส้นทางเริ่มต้นเมื่อเปิดแอป
//
//
//     routes: [
//       // กำหนดเส้นทางสำหรับหน้า Contact พร้อมแอนิเมชัน Scale Transition
//     GoRoute(
//     path: '/Login',
//     pageBuilder: (context, state) {
//       return CustomTransitionPage(
//         key: state.pageKey,
//         child: Login(),
//         transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           // สร้าง Scale Transition
//           return SlideTransition(
//             position: Tween<Offset>(
//               begin: Offset(0.0, 1.0), // End at center
//               end:  Offset.zero , // Start from right
//             ).animate(animation),
//             child: child,
//           );
//         },
//       );
//     },
//     routes: [
//
//     ],
//   ), GoRoute(
//     path: '/InputOtp',
//     pageBuilder: (context, state) {
//       return CustomTransitionPage(
//         key: state.pageKey,
//         child: InputOtp(),
//         transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           // สร้าง Scale Transition
//           return SlideTransition(
//             position: Tween<Offset>(
//               begin: Offset(0.0, 1.0), // End at center
//               end:  Offset.zero , // Start from right
//             ).animate(animation),
//             child: child,
//           );
//         },
//       );
//     },
//     routes: [
//
//     ],
//   ),
//
//       ShellRoute(
//
//         // navigatorKey: _shellNavigatorKey,
//         builder: (BuildContext context, GoRouterState state, Widget child) {
//           return NavigationBar(child: child);
//         },
//
//         routes: [
//           // GoRoute(
//           //   path: '/home',
//           //   builder: (BuildContext context, GoRouterState state) {
//           //     return  HomePage(child: Container(),);
//           //   },
//           // ),
//           GoRoute(
//             path: '/home',
//             pageBuilder: (context, state) {
//               return NoTransitionPage(child: HomePage());
//               return CustomTransitionPage(
//                 key: state.pageKey,
//                 child: HomePage(),
//                 transitionsBuilder: (context, animation, secondaryAnimation, child) {
//                   // สร้าง Scale Transition
//                   return SlideTransition(
//                     position: Tween<Offset>(
//                       begin: Offset(0.0, 1.0), // End at center
//                       end:  Offset.zero , // Start from right
//                     ).animate(animation),
//                     child: child,
//                   );
//                 },
//               );
//             },
//             routes: [
//
//             ],
//           ),
//
//           GoRoute(
//             path: '/Asc',
//
//             pageBuilder: (context, state) {
//               return NoTransitionPage(child: Asc());
//               return CustomTransitionPage(
//                 key: state.pageKey,
//                 child: const Asc(),
//                 fullscreenDialog: true,
//                 transitionsBuilder: (context, animation, secondaryAnimation, child) {
//                   // สร้าง Scale Transition
//                   // return CupertinoPageTransition(
//                   //   linearTransition: true,
//                   //   secondaryRouteAnimation: secondaryAnimation,
//                   //   primaryRouteAnimation: animation,
//                   //   child: child,
//                   //
//                   // );
//                   return SlideTransition(
//                     position: Tween<Offset>(
//                       begin: Offset(0.0, 1.0), // End at center
//                       end:  Offset.zero , // Start from right
//                     ).animate(animation),
//                     child: child,
//                   );
//                 },
//               );
//             },
//           ),
//           // GoRoute(
//           //   path: '/ReportOrderAll',
//           //
//           //   pageBuilder: (context, state) {
//           //     return CustomTransitionPage(
//           //       key: state.pageKey,
//           //       child: const ReportOrderAll(),
//           //       fullscreenDialog: true,
//           //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           //         // สร้าง Scale Transition
//           //         // return CupertinoPageTransition(
//           //         //   linearTransition: true,
//           //         //   secondaryRouteAnimation: secondaryAnimation,
//           //         //   primaryRouteAnimation: animation,
//           //         //   child: child,
//           //         //
//           //         // );
//           //         return SlideTransition(
//           //           position: Tween<Offset>(
//           //             begin: Offset(0.0, 1.0), // End at center
//           //             end:  Offset.zero , // Start from right
//           //           ).animate(animation),
//           //           child: child,
//           //         );
//           //       },
//           //     );
//           //   },
//           // ),
//           // GoRoute(
//           //   path: '/MaterialReport',
//           //
//           //   pageBuilder: (context, state) {
//           //     return CustomTransitionPage(
//           //       key: state.pageKey,
//           //       child: const MaterialReport(),
//           //       fullscreenDialog: true,
//           //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           //         // สร้าง Scale Transition
//           //         // return CupertinoPageTransition(
//           //         //   linearTransition: true,
//           //         //   secondaryRouteAnimation: secondaryAnimation,
//           //         //   primaryRouteAnimation: animation,
//           //         //   child: child,
//           //         //
//           //         // );
//           //         return SlideTransition(
//           //           position: Tween<Offset>(
//           //             begin: Offset(0.0, 1.0), // End at center
//           //             end:  Offset.zero , // Start from right
//           //           ).animate(animation),
//           //           child: child,
//           //         );
//           //       },
//           //     );
//           //   },
//           // ),
//         ],
//       )
//
//     ],
//   );
// }
