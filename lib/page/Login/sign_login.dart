import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/service/fcm_service.dart';
import 'package:washlover_driver/service/local_storage.dart';
import 'package:washlover_driver/theme/custom_themes.dart';
// import '../../widgets/snackbar.dart';

class sign_login extends ConsumerStatefulWidget {
  const sign_login({super.key});

  @override
  ConsumerState<sign_login> createState() => _sign_loginState();
}

class _sign_loginState extends ConsumerState<sign_login> {
  TextEditingController loginphoneController = TextEditingController();
  TextEditingController loginPasswordController = TextEditingController();

  final FocusNode focusNodephone = FocusNode();
  final FocusNode focusNodePassword = FocusNode();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  final _focusPhone = FocusNode();
  final _focusPassword = FocusNode();

  bool _obscurePassword = true;


  @override
  void dispose() {
    focusNodephone.dispose();
    focusNodePassword.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocus,
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10.0),
      child: TextField(
        focusNode: focusNode,
        controller: controller,
        style: const TextStyle(
          fontFamily: 'WorkSansSemiBold',
          fontSize: 16.0,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          icon: Icon(icon, color: Colors.blue, size: 22.0),
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'WorkSansSemiBold',
            fontSize: 17.0,
          ),
          suffixIcon: isPassword
              ? GestureDetector(
                  child: Icon(
                    _obscurePassword
                        ? FontAwesomeIcons.eye
                        : FontAwesomeIcons.eyeSlash,
                    size: 15.0,
                    color: Colors.black,
                  ),
                )
              : null,
        ),
        onSubmitted: (_) {
          if (nextFocus != null) {
            FocusScope.of(context).requestFocus(nextFocus);
          } else {}
        },
        textInputAction: nextFocus != null
            ? TextInputAction.next
            : TextInputAction.go,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localStorage = ref.watch(localStorageServiceProvider);
    return Container(
      padding: const EdgeInsets.only(top: 40.0),
      child: Column(
        children: <Widget>[
          Stack(
            alignment: Alignment.topCenter,
            children: <Widget>[
              Card(
                elevation: 2.0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: SizedBox(
                  width: 350.0,
                  height: 160.0,
                  child: Column(
                    children: <Widget>[
                      _buildTextField(
                        hint: 'เบอร์โทรศัพท์',
                        icon: FontAwesomeIcons.phone,
                        controller: _phoneController,
                        focusNode: _focusPhone,
                        nextFocus: _focusPassword,
                      ),
                      Container(
                        width: 250.0,
                        height: 1.0,
                        color: Colors.grey[400],
                      ),
                      _buildTextField(
                        hint: 'PINN',
                        icon: FontAwesomeIcons.key,
                        controller: _passwordController,
                        focusNode: _focusPassword,
                        isPassword: true,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 140.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: xColors.color2,
                  // gradient:  LinearGradient(
                  //   colors: [xColors.color2, Color(0xFFFDC569)],
                  //   begin: FractionalOffset(0.2, 0.2),
                  //   end: FractionalOffset(1.0, 1.0),
                  //   stops: [0.0, 1.0],
                  //   tileMode: TileMode.clamp,
                  // ),
                  // boxShadow: const [
                  //   BoxShadow(
                  //     color: Color(0xFFFDC569),
                  //     offset: Offset(1.0, 6.0),
                  //     blurRadius: 20.0,
                  //   ),
                  //   BoxShadow(
                  //     color: Color(0xFFFF8E75),
                  //     offset: Offset(1.0, 6.0),
                  //     blurRadius: 20.0,
                  //   ),

                ),
                child: MaterialButton(
                  highlightColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 42.0,
                    vertical: 10.0,
                  ),
                  onPressed: () async {
                    final fcmApi = ref.watch(apiFCM);

                    final token = localStorage.tokenMobile;
                    print('sendNotification');
                    print(token);
                    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
                    int statusCode = await fcmApi.sendNotification(token: token, title: "สวัสดีจาก ${packageInfo.appName}!", body: "เวลา ${DateTime.now()} ยินดีต้อนรับ 🚀");
                    if (statusCode == 200) {
                      print("✅ ส่งแจ้งเตือนสำเร็จ");
                    } else {
                      print("❌ ส่งแจ้งเตือนไม่สำเร็จ");
                    }
                    context.go('/home');
                  },
                  child:  Text(
                    'LOGIN',
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith( color: Colors.white,  fontWeight: FontWeight.bold, height: 1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 100.0,
                height: 1.0,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white10, Colors.white],
                    begin: FractionalOffset(0.0, 0.0),
                    end: FractionalOffset(1.0, 1.0),
                    stops: [0.0, 1.0],
                    tileMode: TileMode.clamp,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.0),
                child: Text(
                  'WashLover Driver',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.0,
                    fontFamily: 'WorkSansMedium',
                  ),
                ),
              ),
              Container(
                width: 100.0,
                height: 1.0,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white, Colors.white10],
                    begin: FractionalOffset(0.0, 0.0),
                    end: FractionalOffset(1.0, 1.0),
                    stops: [0.0, 1.0],
                    tileMode: TileMode.clamp,
                  ),
                ),
              ),
            ],
          ),
          // Padding(
          //   padding: const EdgeInsets.only(top: 16.0),
          //   child: TextButton(
          //     onPressed: () {},
          //     child: const Text(
          //       'เข้าสู่ระบบไม่ระบุตัวตน',
          //       style: TextStyle(
          //         decoration: TextDecoration.underline,
          //         color: Colors.white,
          //         fontSize: 16.0,
          //         fontFamily: 'WorkSansMedium',
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}

void _handleLogin() async {}
