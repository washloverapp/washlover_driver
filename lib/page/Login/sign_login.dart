import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:washlover_driver/page/Login/controller.dart';
import 'package:washlover_driver/page_route/controller.dart';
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
  void initState() {
    // TODO: implement initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final localStorage = ref.watch(localStorageServiceProvider);
      if (localStorage.username!.isNotEmpty) {
        _phoneController.text = localStorage.username!;
      }
      if (localStorage.password!.isNotEmpty) {
        _passwordController.text = localStorage.password!;
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    focusNodephone.dispose();
    focusNodePassword.dispose();
    super.dispose();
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

                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium!.copyWith(color: Colors.black, fontWeight: FontWeight.normal),

                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.zero,
                    // icon: Icon(icon, color: xColors.color1, size: 22.0),
                    hintStyle: Theme.of(
                      context,
                    ).textTheme.titleSmall!.copyWith(color: Colors.black54, fontWeight: FontWeight.normal),
                    filled: true,
                    fillColor: CupertinoColors.systemFill,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(FontAwesomeIcons.phone, color: ColorsX.color1),
                    ),

                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white60),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.white60),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.white60),
                    ),

                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: ColorsX.color2),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.white60),
                    ),

                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    errorStyle: Theme.of(
                      context,
                    ).textTheme.labelLarge!.copyWith(color: ColorsX.color2, fontWeight: FontWeight.normal, height: 1),
                  ),

                  keyboardType: TextInputType.number,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                child: TextFormField(
                  controller: _passwordController,
                  validator: (value) => value!.isEmpty ? 'กรอกรหัสผ่าน' : null,

                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium!.copyWith(color: Colors.black, fontWeight: FontWeight.normal),
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.zero,
                    // icon: Icon(icon, color: xColors.color1, size: 22.0),
                    hintStyle: Theme.of(
                      context,
                    ).textTheme.titleSmall!.copyWith(color: Colors.black54, fontWeight: FontWeight.normal),
                    filled: true,
                    fillColor: CupertinoColors.systemFill,
                    prefixIcon: Icon(FontAwesomeIcons.key, color: ColorsX.color1),
                    suffixIcon: InkWell(
                      onTap: () {
                        _obscurePassword = !_obscurePassword;
                        setState(() {});
                      },
                      child: Icon(
                        !_obscurePassword ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                        size: 20.0,
                        color: ColorsX.color1,
                      ),
                    ),

                    border: InputBorder.none,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.white60),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.white60),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: ColorsX.color2),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.white60),
                    ),

                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    errorStyle: Theme.of(
                      context,
                    ).textTheme.labelLarge!.copyWith(color: ColorsX.color2, fontWeight: FontWeight.normal, height: 1),
                  ),
                  keyboardType: TextInputType.text,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: InkWell(
              focusColor: Colors.transparent,
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onTap: ref.watch(checkLoginController).isLoading
                  ? null
                  : () async {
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
                          localStorage.saveUsername(_phoneController.text);
                          localStorage.savePassword(_passwordController.text);
                          localStorage.saveUserData(data);
                          ref.read(getUserDataProvider.notifier).getData();

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text('เข้าสู่ระบบสำเร็จ'), backgroundColor: ColorsX.suc));
                          context.go('/home');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('เบอร์โทร หรือ รหัสผ่านไม่ถูกต้อง!'),
                              backgroundColor: ColorsX.color2,
                            ),
                          );
                        }
                      }
                    },
              child: Container(
                // margin: const EdgeInsets.symmetric(horizontal: 24),
                // width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [ColorsX.color1, ColorsX.color1],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
                  ],
                ),
                child: ref.watch(checkLoginController).isLoading
                    ? Center(
                        child: Container(
                          height: 40,
                          width: 40,
                          padding: const EdgeInsets.all(5),
                          child: CircularProgressIndicator(
                            strokeCap: StrokeCap.round,
                            color: Colors.white,
                            strokeWidth: 5,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, color: Colors.white, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'LOGIN',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ],
                      ),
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
                padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 20),
                child: Text(
                  'Version ${localStorage.applicationVersion}',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: CupertinoColors.secondaryLabel,
                    fontWeight: FontWeight.normal,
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

Future<void> checkVersion(BuildContext context) async {
  final PackageInfo packageInfo = await PackageInfo.fromPlatform();

  if (Platform.isAndroid) {
    final playStore = PlayStoreSearchAPI();
    // playStore.debugLogging = true;
    final results = await playStore.lookupById(packageInfo.packageName, language: 'th', country: 'th');

    if (results == null) {
      return;
    }

    final description = playStore.description(results);
    final minAppVersion = playStore.minAppVersion(results);
    final releaseNotes = playStore.releaseNotes(results);

    final version = playStore.version(results).toString();
    final version_old = packageInfo.version;

    print('version: $version');
    print('version_old: $version_old');
    print('description: $description');
    print('releaseNotes: $releaseNotes');

    var array0_old = version_old.split(".")[0];
    var array0_new = version.split(".")[0];

    var array1_old = version_old.split(".")[1];
    var array1_new = version.split(".")[1];

    var array2_old = version_old.split(".")[2];
    var array2_new = version.split(".")[2];
    var update = false;
    if (int.parse(array0_new) > int.parse(array0_old)) {
      update = true;
    } else if (int.parse(array1_new) > int.parse(array1_old)) {
      update = true;
    } else {
      if (int.parse(array2_new) > int.parse(array2_old)) {
        update = true;
      }
    }
    if (update) {
      String txt = '';
      txt = 'เวอร์ชั่น ${version}\n${releaseNotes}';
      bool ok = await AlertDialogs().Alert(context, 'แจ้งเตือนอัพเดทเวอร์ชั่น', txt, okText: 'อัพเดทตอนนี้');
      if (ok) {
        final url = playStore.lookupURLById(packageInfo.packageName, country: 'TH', language: 'th')!;
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        exit(0);
      }
    }
  } else if (Platform.isIOS) {
    final iTunes = ITunesSearchAPI();
    // iTunes.debugLogging = true;
    final resultsFuture = await iTunes.lookupByBundleId(packageInfo.packageName, language: 'th', country: 'th');
    if (resultsFuture == null) {
      return;
    }
    print('results: $resultsFuture');
    final version = iTunes.version(resultsFuture).toString();
    final version_old = packageInfo.version;
    final descriptioniTunes = iTunes.description(resultsFuture);
    final releaseNotesiTunes = iTunes.releaseNotes(resultsFuture);
    print('versioniTunes: $version');
    // print('descriptioniTunes: $descriptioniTunes');
    print('releaseNotesiTunes: $releaseNotesiTunes');

    var array0_old = version_old.split(".")[0];
    var array0_new = version.split(".")[0];

    var array1_old = version_old.split(".")[1];
    var array1_new = version.split(".")[1];

    var array2_old = version_old.split(".")[2];
    var array2_new = version.split(".")[2];
    var update = false;
    if (int.parse(array0_new) > int.parse(array0_old)) {
      update = true;
    } else if (int.parse(array1_new) > int.parse(array1_old)) {
      update = true;
    } else {
      if (int.parse(array2_new) > int.parse(array2_old)) {
        update = true;
      }
    }
    if (update) {
      String txt = '';
      txt = 'เวอร์ชั่น ${version}\n${releaseNotesiTunes}';
      bool ok = await AlertDialogs().Alert(context, 'แจ้งเตือนอัพเดทเวอร์ชั่น', txt, okText: 'อัพเดทตอนนี้');
      if (ok) {
        final url = iTunes.lookupURLById(packageInfo.packageName, country: 'TH')!;
        await launchUrl(Uri.parse(url), mode: LaunchMode.platformDefault);
        exit(0);
      }
    }
  }
}

class AlertDialogs {
  Future<bool> Alert(BuildContext context, String title, String content, {String okText = 'ตกลง'}) async {
    // todo : showDialog for ios
    bool ok = await showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
        content: Text(content, style: Theme.of(context).textTheme.bodyMedium!, textAlign: TextAlign.start),
        actions: <Widget>[
          CupertinoDialogAction(
            isDefaultAction: true,
            child: Text(okText, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    return ok;
  }
}
