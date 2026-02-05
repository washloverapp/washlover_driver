import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:washlover_driver/page/Layouts/controller.dart';
import 'package:washlover_driver/page/history/controller.dart';
import 'package:washlover_driver/page/home/controller.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class History extends ConsumerStatefulWidget {
  const History({super.key});

  @override
  ConsumerState<History> createState() => _HistoryState();
}

class _HistoryState extends ConsumerState<History> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(apiStatusProvider.notifier).get();
      ref.read(getHistoryProvider.notifier).get();
    });
  }

  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final state = ref.watch(apiStatusProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final isOnlineNotifier = ref.watch(isOnlineProvider.notifier);
    final slideTop = ref.watch(slideTopProvider);
    final getHistory = ref.watch(getHistoryProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 200),
              // height: sizeH * .1 ,
              // height: slideTop ? sizeH * .12 : 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          SelectableText(
                            'ประวัติ',

                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 5,
                        children: [
                          // Icon(Icons.circle, color: !isOnline ? xColors.color2 : xColors.suc),
                          InkWell(
                            onTap: () {
                              ref.read(getHistoryProvider.notifier).get();
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 5,
                              children: [
                                Icon(Icons.refresh, size: 30, color: Colors.white),
                                // Icon(Icons.circle, color: !isOnline ? xColors.color2 : xColors.suc),
                                // Text(
                                //   !isOnline ? "ออฟไลน์" : "ออนไลน์",
                                //   style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                //     color: !isOnline ? xColors.color2 : xColors.suc,
                                //     fontWeight: FontWeight.bold,
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                          // Text(
                          //   !isOnline ? "ออฟไลน์" : "ออนไลน์",
                          //   style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          //     color: !isOnline ? xColors.color2 : xColors.suc,
                          //     fontWeight: FontWeight.bold,
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: state.when(
                data: (apiState) {
                  return Stack(
                    children: [
                      getHistory.when(
                        data: (listHistory) {
                          return SingleChildScrollView(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 5),
                              child: Column(
                                // spacing: 10,
                                children: [
                                  for (int i = 0; i < listHistory.length; i++)
                                    Card(
                                      elevation: 10,
                                      shadowColor: CupertinoColors.systemGrey6,

                                      child: SizedBox(
                                        height: sizeH * .12,
                                        child: Row(
                                          children: [
                                            // CircleAvatar(
                                            //   backgroundColor: _getStatusColor(
                                            //     jobDetail['status'],
                                            //   ).withOpacity(0.2),
                                            //   child: Icon(
                                            //     _getStatusIcon(jobDetail['status']),
                                            //     color: _getStatusColor(jobDetail['status']),
                                            //   ),
                                            // ),
                                            // const SizedBox(width: 12),
                                            Padding(
                                              padding: const EdgeInsets.only(left: 5),
                                              child: Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  Icon(
                                                    FontAwesomeIcons.locationPin,
                                                    color: Colors.red,
                                                    size: sizeH * .065,
                                                  ),
                                                  Container(
                                                    padding: EdgeInsets.only(bottom: 10),
                                                    child: Text(
                                                      listHistory[i]['id'].toString(),
                                                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                                        color: Colors.white,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.all(5),
                                                child: SingleChildScrollView(
                                                  physics: NeverScrollableScrollPhysics(),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 5,
                                                        children: [
                                                          Icon(Icons.check_circle, color: ColorsX.color4),
                                                          Text(
                                                            listHistory[i]['jobs_titles'].toString() ?? '',
                                                            style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                              fontWeight: FontWeight.bold,
                                                              color: ColorsX.color4,
                                                              height: 1,
                                                            ),
                                                          ),

                                                          Text(
                                                            '(รหัส : ${listHistory[i]['device_id'].toString().length >= 11 ? listHistory[i]['device_id'].toString().substring(5, 11).toUpperCase() : listHistory[i]['device_id'].toString() ?? ''})',
                                                            style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                              fontWeight: FontWeight.bold,
                                                              height: 1,
                                                            ),
                                                          ),
                                                        ],
                                                      ),

                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 5,
                                                        children: [
                                                          Icon(Icons.stars_rounded, color: ColorsX.color2),
                                                          Row(
                                                            spacing: 5,
                                                            children: [
                                                              Text(
                                                                'คะแนน',
                                                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                                  fontWeight: FontWeight.normal,
                                                                ),
                                                              ),
                                                              Text(
                                                                '${NumberFormat('#,##0.00').format(listHistory[i]['point'] ?? 0)}',
                                                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                                  fontWeight: FontWeight.bold,
                                                                  color: ColorsX.color2,
                                                                ),
                                                              ),
                                                              Text(
                                                                'แต้ม',
                                                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                                  fontWeight: FontWeight.normal,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                      // Row(
                                                      //   children: [
                                                      //     Icon(Icons.timelapse, color: Colors.amber, size: 20),
                                                      //     Text(
                                                      //       jobDetail['set_at'] ?? '',
                                                      //       style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                      //         fontWeight: FontWeight.normal,
                                                      //         height: 1,
                                                      //       ),
                                                      //     ),
                                                      //   ],
                                                      // ),
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 5,
                                                        children: [
                                                          Icon(Icons.currency_bitcoin, color: ColorsX.color1),

                                                          Row(
                                                            spacing: 5,
                                                            children: [
                                                              Text(
                                                                'จำนวนเงิน',
                                                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                                  fontWeight: FontWeight.normal,
                                                                ),
                                                              ),
                                                              Text(
                                                                listHistory[i]['price'].toString(),
                                                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                                  fontWeight: FontWeight.bold,
                                                                  color: ColorsX.color1,
                                                                ),
                                                              ),
                                                              Text(
                                                                'บาท',
                                                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                                  fontWeight: FontWeight.normal,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.end,
                                                        spacing: 5,
                                                        children: [
                                                          Icon(
                                                            CupertinoIcons.hand_thumbsup_fill,
                                                            color: ColorsX.color1,
                                                          ),

                                                          Row(
                                                            spacing: 5,
                                                            children: [
                                                              // Text(
                                                              //   'จำนวนเงิน',
                                                              //   style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                              //     fontWeight: FontWeight.normal,
                                                              //   ),
                                                              // ),
                                                              Text(
                                                                listHistory[i]['driver_like'].toString(),
                                                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                                  fontWeight: FontWeight.normal,
                                                                  color: ColorsX.color1,
                                                                ),
                                                              ),
                                                              // Text(
                                                              //   'บาท',
                                                              //   style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                              //     fontWeight: FontWeight.normal,
                                                              //   ),
                                                              // ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (listHistory[i]['status'] == 2)
                                              Container(
                                                alignment: Alignment.center,
                                                padding: EdgeInsets.symmetric(horizontal: 10),
                                                decoration: BoxDecoration(
                                                  color: ColorsX.color4,
                                                  borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
                                                ),

                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    RotatedBox(
                                                      quarterTurns: 1,
                                                      child: Text(
                                                        listHistory[i]['jobs_msg'] ?? '',
                                                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            if (listHistory[i]['status'] == 4)
                                              Container(
                                                alignment: Alignment.center,
                                                padding: EdgeInsets.symmetric(horizontal: 5),
                                                decoration: BoxDecoration(
                                                  color: ColorsX.color4,
                                                  borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
                                                ),

                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    RotatedBox(
                                                      quarterTurns: 1,
                                                      child: Text(
                                                        listHistory[i]['jobs_msg'] ?? '',
                                                        style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                        error: (error, s) {
                          return Center(child: Text(error.toString()));
                        },
                        loading: () {
                          return Center(
                            child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: ColorsX.color1),
                          );
                        },
                      ),
                    ],
                  );
                },
                error: (error, s) {
                  return Center(child: Text(error.toString()));
                },
                loading: () {
                  return Center(
                    child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: ColorsX.color1),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
