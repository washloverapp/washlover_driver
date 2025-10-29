import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:washlover_driver/service/api_status_controller.dart';

class xColors {
  // static const Color color1 = Color.fromRGBO(150,56,29, 1);

  static MaterialColor color1 = generateColor(Color.fromRGBO(51, 150, 211, 1));
  static MaterialColor color2 = generateColor(Color.fromRGBO(254, 154, 131, 1));
  static const Color color3 = Color.fromRGBO(255, 191, 120, 1);
  static MaterialColor color4 = generateColor(Colors.teal);
  static MaterialColor color5 = generateColor(Colors.brown);
  static MaterialColor bg = generateColor(Color.fromRGBO(238, 246, 255, 1));
  static MaterialColor suc = generateColor(Color.fromRGBO(0, 204, 163, 1));

  static MaterialColor generateColor(Color color) {
    return MaterialColor(color.value, {
      50: Color.fromRGBO(color.red, color.green, color.blue, 0.1),
      100: Color.fromRGBO(color.red, color.green, color.blue, 0.2),
      200: Color.fromRGBO(color.red, color.green, color.blue, 0.3),
      300: Color.fromRGBO(color.red, color.green, color.blue, 0.4),
      400: Color.fromRGBO(color.red, color.green, color.blue, 0.5),
      500: Color.fromRGBO(color.red, color.green, color.blue, 0.6),
      600: Color.fromRGBO(color.red, color.green, color.blue, 0.7),
      700: Color.fromRGBO(color.red, color.green, color.blue, 0.8),
      800: Color.fromRGBO(color.red, color.green, color.blue, 0.9),
      900: Color.fromRGBO(color.red, color.green, color.blue, 1.0),
    });
  }
}

class CustomThemes {
  static final ThemeLight = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    // applyThemeToAll: true,
    primaryColor: xColors.color1,
    colorScheme: ColorScheme.light(primary: xColors.color1),

    // applyThemeToAll: true,
    scaffoldBackgroundColor: xColors.bg,
    cardColor: xColors.color3,
    primaryColorLight: xColors.color1,
    fontFamily: GoogleFonts.kanit().fontFamily,
    textTheme: GoogleFonts.kanitTextTheme(ThemeData.light().textTheme),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: xColors.color1,
      selectionColor: xColors.color3,
      selectionHandleColor: xColors.color1,
    ),
    appBarTheme: AppBarTheme(
      scrolledUnderElevation: 0,
      backgroundColor: CupertinoColors.white,
      // color: mainColor
    ),

    datePickerTheme: DatePickerThemeData(
      confirmButtonStyle: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          return Colors.black;
        }),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          return Colors.black;
        }),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      contentTextStyle: TextStyle(
        fontFamily: GoogleFonts.kanit().fontFamily,
        fontWeight: FontWeight.w500,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          return xColors.color1;
        }),
      ),
    ),

    bottomSheetTheme: BottomSheetThemeData(backgroundColor: CupertinoColors.white),
    switchTheme: SwitchThemeData(
      // thumbColor: WidgetStateProperty.all(Colors.teal.shade50),
      thumbColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.selected)) {
          return xColors.color3;
        } else {
          return Colors.grey.shade100;
        }
      }),
      trackColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.selected)) {
          return xColors.color1;
        } else {
          return Colors.grey.shade400;
        }
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.transparent;
        } else {
          return Colors.transparent;
        }
      }),
    ),

    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      // backgroundColor: Colors.red,
      height: 50,
      indicatorColor: xColors.color3,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.all(
        TextStyle(color: xColors.color1, fontFamily: 'Prompt', fontWeight: FontWeight.w500),
      ),
      // overlayColor: WidgetStateProperty.all(
      //   materialcolor.shade200,
      // ),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((Set<WidgetState> states) {
        return IconThemeData(applyTextScaling: true, color: xColors.color1, size: 24);
      }),
      indicatorShape: null,
    ),
    tabBarTheme: TabBarThemeData(indicatorColor: xColors.color1),

    // timePickerTheme: TimePickerThemeData(
    //   dayPeriodTextStyle: textStyle,
    //   helpTextStyle: textStyle,
    //   dialTextStyle: textStyle,
    //   hourMinuteTextStyle: textStyle,
    // ),
    // appBarTheme: AppBarTheme(
    //   surfaceTintColor: Colors.transparent,
    //   titleTextStyle: const TextStyle(fontSize: 18, fontFamily: 'Prompt', fontWeight: FontWeight.w500),
    //   // foregroundColor: CustomColors.color3,
    //   // color: CustomColors.color1,
    //   elevation: 5,
    //   // iconTheme: IconThemeData(color: CustomColors.color3),
    //   // systemOverlayStyle: SystemUiOverlayStyle.dark,
    // ),
  );
  static final ThemeDark = ThemeData(
    useMaterial3: true,
    // appBarTheme: AppBarTheme(
    //  color: Colors.black
    // ),
    scaffoldBackgroundColor: CupertinoColors.darkBackgroundGray,
    brightness: Brightness.dark,
    primaryColor: xColors.color1,
    colorScheme: ColorScheme.dark(primary: xColors.color1),
    fontFamily: GoogleFonts.kanit().fontFamily,
    textTheme: GoogleFonts.kanitTextTheme(ThemeData.light().textTheme),
    cardColor: xColors.color3,
    primaryColorLight: xColors.color1,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: xColors.color1,
      selectionColor: xColors.color1,
      selectionHandleColor: xColors.color1,
    ),
    appBarTheme: AppBarTheme(
      scrolledUnderElevation: 0,
      backgroundColor: CupertinoColors.darkBackgroundGray,
      // color: mainColor
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: CupertinoColors.darkBackgroundGray),
    tabBarTheme: TabBarThemeData(indicatorColor: xColors.color1),
    snackBarTheme: SnackBarThemeData(
      contentTextStyle: TextStyle(
        fontFamily: GoogleFonts.kanit().fontFamily,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

Widget restart_api(WidgetRef ref, BuildContext context) {
  return Scaffold(
    body: Center(
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: xColors.color1.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Icon(Icons.desktop_access_disabled_rounded, color: xColors.color2, size: 50),

            Text(
              'เกิดปัญหาในการเชื่อมต่อ!',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(),
            ),
            Text(
              'กำลังแก้ไขระบบให้กลับมาใช้งานได้อีกครั้ง',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(),
            ),
            Text('กรุณารอสักครู่...', style: Theme.of(context).textTheme.titleMedium!.copyWith()),
            ref.watch(ReStartApiStatus).isLoading
                ? Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                      strokeCap: StrokeCap.round,
                      color: xColors.color1,
                    ),
                  )
                : Material(
                    color: xColors.color1,

                    shape: CircleBorder(),
                    child: InkWell(
                      splashColor: CupertinoColors.systemGrey4,

                      onTap: () async {
                        // ref.read(dataApiStatus.notifier).state = true;
                        // ref.read(dataApiStatus.notifier).state = await ref.read(apiStatus).get(context);
                        ref.read(ReStartApiStatus.notifier).getApi(500, ref, context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(shape: BoxShape.circle),
                        child: Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                          size: 30,
                          // color: Colors.redAccent,
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    ),
  );
}
