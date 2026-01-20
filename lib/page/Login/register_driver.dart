import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:washlover_driver/page/Login/controller.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/service/local_storage.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class RegisterDriver extends ConsumerStatefulWidget {
  const RegisterDriver({super.key});

  @override
  ConsumerState<RegisterDriver> createState() => _RegisterDriverState();
}

class _RegisterDriverState extends ConsumerState<RegisterDriver> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ref.read(apiStatusProvider.notifier).get();
    });
  }

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final state = ref.watch(apiStatusProvider);
    final phoneController = ref.watch(phoneControllerProvider);
    final passController = ref.watch(passControllerProvider);
    final nameController = ref.watch(nameControllerProvider);

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Material(
                      color: CupertinoColors.systemGrey6,
                      elevation: 10,
                      shadowColor: CupertinoColors.systemGrey6,
                      shape: CircleBorder(),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.chevron_left, color: CupertinoColors.secondaryLabel, size: sizeH * .03),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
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
                            child: Icon(Icons.delivery_dining, color: ColorsX.color1, size: sizeH * .1),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          'สมัคร (คนขับรถ)',
                          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            color: CupertinoColors.secondaryLabel,
                            fontWeight: FontWeight.normal,
                            height: 1,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            spacing: 10,
                            children: <Widget>[
                              Column(
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                                    child: TextFormField(
                                      controller: phoneController,
                                      validator: (value) => value!.isEmpty ? 'กรอกเบอร์โทร' : null,

                                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.normal,
                                      ),

                                      decoration: InputDecoration(
                                        labelText: 'เบอร์โทรศัพท์ (ใช้สำหรับเข้าสู่ระบบ)',
                                        labelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                                          color: CupertinoColors.secondaryLabel,
                                          fontWeight: FontWeight.normal,
                                          height: 1,
                                        ),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                                        // icon: Icon(icon, color: xColors.color1, size: 22.0),
                                        hintStyle: Theme.of(context).textTheme.titleSmall!.copyWith(
                                          color: Colors.black54,
                                          fontWeight: FontWeight.normal,
                                        ),
                                        filled: true,
                                        fillColor: CupertinoColors.systemFill,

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
                                        errorStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
                                          color: ColorsX.color2,
                                          fontWeight: FontWeight.normal,
                                          height: 1,
                                        ),
                                      ),

                                      keyboardType: TextInputType.number,
                                    ),
                                  ),

                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                                    child: TextFormField(
                                      controller: nameController,

                                      validator: (value) => value!.isEmpty ? 'กรอกชื่อเล่น' : null,

                                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.normal,
                                      ),

                                      decoration: InputDecoration(
                                        labelText: 'ชื่อเรียก (Nickname)',
                                        labelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                                          color: CupertinoColors.secondaryLabel,
                                          fontWeight: FontWeight.normal,
                                          height: 1,
                                        ),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                                        // icon: Icon(icon, color: xColors.color1, size: 22.0),
                                        hintStyle: Theme.of(context).textTheme.titleSmall!.copyWith(
                                          color: Colors.black54,
                                          fontWeight: FontWeight.normal,
                                        ),
                                        filled: true,
                                        fillColor: CupertinoColors.systemFill,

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
                                        errorStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
                                          color: ColorsX.color2,
                                          fontWeight: FontWeight.normal,
                                          height: 1,
                                        ),
                                      ),
                                      keyboardType: TextInputType.text,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                                    child: TextFormField(
                                      controller: passController,
                                      validator: (value) => value!.isEmpty ? 'กรอกรหัสผ่าน' : null,

                                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.normal,
                                      ),

                                      decoration: InputDecoration(
                                        labelText: 'ตั้งรหัสผ่าน',
                                        labelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                                          color: CupertinoColors.secondaryLabel,
                                          fontWeight: FontWeight.normal,
                                          height: 1,
                                        ),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                                        // icon: Icon(icon, color: xColors.color1, size: 22.0),
                                        hintStyle: Theme.of(context).textTheme.titleSmall!.copyWith(
                                          color: Colors.black54,
                                          fontWeight: FontWeight.normal,
                                        ),
                                        filled: true,
                                        fillColor: CupertinoColors.systemFill,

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
                                        errorStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
                                          color: ColorsX.color2,
                                          fontWeight: FontWeight.normal,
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
                                child: Material(
                                  elevation: 10,
                                  shadowColor: CupertinoColors.systemGrey6,
                                  borderRadius: BorderRadius.circular(25),
                                  child: Container(
                                    // margin: const EdgeInsets.only(top: 140.0),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(25),
                                      color: ColorsX.color2,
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
                                              Map<String, dynamic> data = await ref
                                                  .read(registerController.notifier)
                                                  .register(
                                                    phoneController.text,
                                                    nameController.text,
                                                    passController.text,
                                                  );
                                              if (data.isNotEmpty) {
                                                if (data['message'] == 'success') {
                                                  final localStorage = ref.watch(localStorageServiceProvider);
                                                  localStorage.saveUsername(phoneController.text);
                                                  localStorage.savePassword(passController.text);
                                                  phoneController.clear();
                                                  nameController.clear();
                                                  passController.clear();
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text(data['message'] ?? ''),
                                                      backgroundColor: ColorsX.suc,
                                                    ),
                                                  );
                                                  setState(() {});
                                                  Navigator.of(context).pop();
                                                } else {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text(data['message'] ?? ''),
                                                      backgroundColor: ColorsX.color2,
                                                    ),
                                                  );
                                                }
                                              } else {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text('ไม่สามารถบันทึกได้ กรุณาลองใหม่อีกครั้ง!'),
                                                    backgroundColor: ColorsX.color2,
                                                  ),
                                                );
                                              }
                                            }
                                          },
                                          child: Row(
                                            spacing: 10,
                                            children: [
                                              Icon(Icons.delivery_dining, color: ColorsX.color1),
                                              Text(
                                                'สมัคร (คนขับรถ)',
                                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.normal,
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
                                      'WashLover Driver',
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
      ),
    );
  }
}
