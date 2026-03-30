import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:washlover_driver/page/home/controller.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class AlertComfirm extends ConsumerStatefulWidget {
  int type;

  AlertComfirm(this.type, {super.key});

  @override
  ConsumerState<AlertComfirm> createState() => _ProductCartState();
}

class _ProductCartState extends ConsumerState<AlertComfirm> {
  List<dynamic> listPay = [
    {'id': 0, 'name': 'เงินสด'},
    {'id': 1, 'name': 'เงินโอน'},
  ];
  Map<String, dynamic> payData = {'id': 0, 'name': 'เงินสด'};
  bool save = false;
  TextEditingController txtController = TextEditingController();

  bool payCash = false;
  String? _errorMessage;

  String? _validateInput(String? value) {
    if (value == null || value.isEmpty) {
      return 'ใส่จำนวนเงิน!';
    }
    // Add more validation rules as needed
    return null; // Valid
  }

  void _validateAndSetError() {
    setState(() {
      _errorMessage = _validateInput(txtController.text);
    });
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _validateAndSetError();
    });
    super.initState();
  }

  @override
  void dispose() {
    txtController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final listProductCart = ref.watch(listProductCartProvider);
    // final listProductCartNotifier = ref.read(listProductCartProvider.notifier);
    double sizeH = MediaQuery.sizeOf(context).height;
    // double totalMoney = 0;
    // for (var i = 0; i < listProductCart.length; i++) {
    //   if (!listProductCart[i]['free']) {
    //     totalMoney += double.parse(listProductCart[i]['price_total'].toString());
    //   }
    //
    //   // print('totalMoney--x');
    //   // print(totalMoney);
    // }
    final jobDetail = ref.watch(jobDetailProvider);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      child: SizedBox(
        // height: ((sizeH * .1) + 300),
        // height: 200,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return Container(
              decoration: BoxDecoration(
                // color: Colors.white,
                // gradient: LinearGradient(
                //   begin: Alignment.topLeft,
                //   end: Alignment.bottomRight,
                //   stops: [0.1, 0.9],
                //   colors: [
                //     CupertinoColors.systemGroupedBackground,
                //
                //     widget.type == 2 ? Colors.red.withOpacity(.7) :   xColors.color4.withOpacity(.5),
                //   ],
                //   // center: Alignment.centerLeft,
                //   // focal: Alignment.topRight,
                //   // focalRadius: 5,
                // ),
                // // borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                //
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                // image: DecorationImage(image: AssetImage('assets/image/logo_no_bg.png'), fit: BoxFit.cover, alignment: Alignment(0, 0), opacity: .1),
              ),
              // decoration: BoxDecoration(
              //   color: widget.type == 2 ? Colors.red.withOpacity(.7) : xColors.color3.withOpacity(.8),
              //   borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              //   image: DecorationImage(image: AssetImage('assets/image/logo_no_bg.png'), fit: BoxFit.cover, alignment: Alignment(0, 0), opacity: .1),
              // ),
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    Text(
                                      'ยืนยันการรับงาน',
                                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                        color: ColorsX.color1,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  spacing: 10,
                                  children: [
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Icon(FontAwesomeIcons.locationPin, color: Colors.red, size: sizeH * .065),
                                        Container(
                                          padding: EdgeInsets.only(bottom: 10),
                                          child: Text(
                                            jobDetail['id'].toString(),
                                            style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            spacing: 5,
                                            children: [
                                              Icon(Icons.account_circle, color: ColorsX.color1),
                                              Text(
                                                jobDetail['jobs_titles'].toString() ?? '',
                                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  height: 1,
                                                  color: ColorsX.color1,
                                                ),
                                              ),

                                              Text(
                                                '(รหัส : ${jobDetail['device_id'].toString().length >= 14 ? jobDetail['device_id'].toString().substring(6, 14) : jobDetail['device_id'].toString() ?? ''})',
                                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  height: 1,
                                                ),
                                              ),
                                            ],
                                          ),

                                          Row(
                                            spacing: 5,
                                            children: [
                                              Icon(Icons.stars_rounded, color: ColorsX.color2),
                                              Row(
                                                spacing: 5,
                                                children: [
                                                  Text(
                                                    'คะแนน',
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                                  ),
                                                  Text(
                                                    '${NumberFormat('#,##0.00').format(jobDetail['point'] ?? 0)}',
                                                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                      fontWeight: FontWeight.bold,
                                                      color: ColorsX.color4,
                                                    ),
                                                  ),
                                                  Text(
                                                    'แต้ม',
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          Row(
                                            spacing: 5,
                                            children: [
                                              Icon(Icons.currency_bitcoin, color: ColorsX.color1),

                                              Row(
                                                spacing: 5,
                                                children: [
                                                  Text(
                                                    'จำนวนเงิน',
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                                  ),
                                                  Text(
                                                    jobDetail['price'].toString(),
                                                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                      fontWeight: FontWeight.bold,
                                                      color: ColorsX.color1,
                                                    ),
                                                  ),
                                                  Text(
                                                    'บาท',
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.normal),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          Row(
                            children: [
                              if (!save)
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      // if (listOrderSub.isEmpty) {
                                      //   return;
                                      // }
                                      // if (listOrderSub[0]['platform_id'] != 0 && widget.type == 0){
                                      //   _validateAndSetError();
                                      //   if (_errorMessage != null) {
                                      //     return;
                                      //   }
                                      // }

                                      save = true;
                                      setState(() {});
                                    },
                                    child: Material(
                                      color: Colors.white,
                                      elevation: 0,

                                      borderRadius: BorderRadius.circular(30),
                                      child: Container(
                                        decoration: ShapeDecoration(color: ColorsX.color1, shape: StadiumBorder()),

                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,

                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(15),
                                              child: Row(
                                                spacing: 10,
                                                children: [
                                                  Icon(
                                                    Icons.delivery_dining,
                                                    color: widget.type == 0 ? ColorsX.color1 : Colors.white,
                                                    size: 22,
                                                  ),
                                                  Text(
                                                    'กดรับงาน',
                                                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.w700,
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
                                ),
                              if (save)
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            save = false;
                                            setState(() {});
                                          },
                                          child: Material(
                                            color: CupertinoColors.systemGrey5,
                                            elevation: 0,
                                            borderRadius: BorderRadius.horizontal(left: Radius.circular(30)),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,

                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.all(15),
                                                  child: Text(
                                                    'ยกเลิก',
                                                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                                      color: ColorsX.color1,
                                                      fontWeight: FontWeight.normal,
                                                      height: 1,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: InkWell(
                                          onTap: () async {
                                            // if (widget.type == 0) {
                                            //   bool save = await ref.read(orderUpdateController.notifier).OrderUpdate(ref, context, productOrder['id'], 0, txtController.text,payData['name']);
                                            //   // print('save--------------x');
                                            //   // print(save);
                                            //   if (save) {
                                            //     Navigator.of(context).pop(true);
                                            //   }
                                            // }
                                            // if (widget.type == 2) {
                                            //   bool save = await ref.read(orderUpdateController.notifier).OrderUpdate(ref, context, productOrder['id'], 2, txtController.text,'ยกเลิก');
                                            //   // print('save--------------x');
                                            //   // print(save);
                                            //   if (save) {
                                            //     Navigator.of(context).pop(true);
                                            //   }
                                            // }

                                            Navigator.of(context).pop(true);
                                          },
                                          child: Material(
                                            color: ColorsX.color1,

                                            elevation: 0,
                                            borderRadius: BorderRadius.horizontal(right: Radius.circular(30)),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.all(15),
                                                  child: Text(
                                                    'ตกลง',
                                                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.normal,
                                                      height: 1,
                                                    ),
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
                            ],
                          ),
                          // // SizedBox(height: sizeH * .02),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
