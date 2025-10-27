import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:washlover_driver/page/Login/controller.dart';
import 'package:washlover_driver/service/local_storage.dart';
import 'package:washlover_driver/theme/custom_themes.dart';
// import '../../widgets/snackbar.dart';

class sign_login extends ConsumerStatefulWidget {
  const sign_login({super.key});

  @override
  ConsumerState<sign_login> createState() => _sign_loginState();
}

class _sign_loginState extends ConsumerState<sign_login> {
  final _formKey = GlobalKey<FormState>();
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
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
      child: TextFormField(
        validator: (value) => value!.isEmpty ? 'กรอกรหัสผ่าน' : null,
        focusNode: focusNode,
        controller: controller,
        style: Theme.of(
          context,
        ).textTheme.titleLarge!.copyWith(color: Colors.black, fontWeight: FontWeight.normal),
        obscureText: isPassword ? _obscurePassword : false,
        decoration: InputDecoration(
          // icon: Icon(icon, color: xColors.color1, size: 22.0),
          hintText: hint,
          hintStyle: Theme.of(
            context,
          ).textTheme.titleLarge!.copyWith(color: Colors.black54, fontWeight: FontWeight.normal),
          filled: true,
          fillColor: Colors.white,
          prefixIcon: Icon(icon, color: xColors.color1),
          suffixIcon: isPassword
              ? GestureDetector(
                  child: Icon(
                    _obscurePassword ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                    size: 15.0,
                    color: Colors.black,
                  ),
                )
              : null,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: xColors.color1.shade300, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Colors.red.shade300, width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Colors.red.shade300, width: 2),
          ),
          errorStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
            color: Colors.red,
            fontWeight: FontWeight.bold,
            height: 1,
          ),
        ),

        textInputAction: nextFocus != null ? TextInputAction.next : TextInputAction.go,
        keyboardType: !isPassword ? TextInputType.number : TextInputType.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localStorage = ref.watch(localStorageServiceProvider);
    return Form(
      key: _formKey,
      child: Column(
        spacing: 10,
        children: <Widget>[
          Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                child: TextFormField(
                  controller: _phoneController,
                  validator: (value) => value!.isEmpty ? 'กรอกเบอร์โทร' : null,

                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.normal,
                  ),

                  decoration: InputDecoration(
                    // icon: Icon(icon, color: xColors.color1, size: 22.0),
                    hintStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: Colors.black54,
                      fontWeight: FontWeight.normal,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(FontAwesomeIcons.phone, color: xColors.color1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: xColors.color1.shade300, width: 2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.red.shade300, width: 2),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.red.shade300, width: 2),
                    ),
                    errorStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),

                  keyboardType: TextInputType.number,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                child: TextFormField(
                  controller: _passwordController,
                  validator: (value) => value!.isEmpty ? 'กรอกรหัสผ่าน' : null,

                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.normal,
                  ),
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    // icon: Icon(icon, color: xColors.color1, size: 22.0),
                    hintStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: Colors.black54,
                      fontWeight: FontWeight.normal,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(FontAwesomeIcons.passport, color: xColors.color1),
                    suffixIcon: InkWell(
                      onTap: () {
                        _obscurePassword = !_obscurePassword;
                        setState(() {});
                      },
                      child: Icon(
                        _obscurePassword ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                        size: 15.0,
                        color: Colors.black,
                      ),
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: xColors.color1.shade300, width: 2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.red.shade300, width: 2),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.red.shade300, width: 2),
                    ),
                    errorStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                  keyboardType: TextInputType.text,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Container(
              // margin: const EdgeInsets.only(top: 140.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: xColors.color2,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MaterialButton(
                    highlightColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 42.0, vertical: 10.0),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        // final fcmApi = ref.watch(apiFCM);
                        //
                        // final token = localStorage.tokenMobile;
                        // print('sendNotification');
                        // print(token);
                        // final PackageInfo packageInfo =
                        //     await PackageInfo.fromPlatform();
                        // int statusCode = await fcmApi.sendNotification(
                        //   token: token,
                        //   title: "สวัสดีจาก ${packageInfo.appName}!",
                        //   body: "เวลา ${DateTime.now()} ยินดีต้อนรับ 🚀",
                        // );
                        // if (statusCode == 200) {
                        //   print("✅ ส่งแจ้งเตือนสำเร็จ");
                        // } else {
                        //   print("❌ ส่งแจ้งเตือนไม่สำเร็จ");
                        // }
                        FocusScope.of(context).requestFocus(FocusNode());
                        Map<String, dynamic> data = await ref
                            .read(checkLoginController.notifier)
                            .checkLogin(_phoneController.text, _passwordController.text);
                        print('checkLogin--------------x');
                        print(data);
                        // print(data.isNotEmpty);
                        // print(data.isEmpty);
                        if (data.isNotEmpty) {
                          localStorage.saveUserData(data);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('เข้าสู่ระบบสำเร็จ'),
                              backgroundColor: xColors.color1,
                            ),
                          );
                          context.go('/home');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('เบอร์โทร หรือ รหัสผ่านไม่ถูกต้อง!'),
                              backgroundColor: xColors.color2,
                            ),
                          );
                        }
                      }
                    },
                    child: Text(
                      'LOGIN',
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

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
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.0),
                child: Text(
                  'WashLover',
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    // height: 1,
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
