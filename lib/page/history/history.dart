import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
        body: Column(
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 200),
              // height: sizeH * .1 ,
              height: slideTop ? sizeH * .12 : 0,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          Text(
                            'ประวัติ',

                            style: Theme.of(context).textTheme.titleMedium!.copyWith(
                              color: Colors.black54,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 5,
                        children: [
                          Icon(Icons.circle, color: !isOnline ? xColors.color2 : xColors.suc),
                          Text(
                            !isOnline ? "ออฟไลน์" : "ออนไลน์",
                            style: Theme.of(context).textTheme.titleMedium!.copyWith(
                              color: !isOnline ? xColors.color2 : xColors.suc,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
                            child: Column(
                              spacing: 10,
                              children: [
                                for (int i = 0; i < listHistory.length; i++)
                                  Card(
                                    margin: EdgeInsets.symmetric(horizontal: 20),
                                    child: Container(
                                      padding: EdgeInsets.all(5),
                                      child: Row(
                                        children: [
                                          Stack(
                                            alignment: Alignment.topCenter,
                                            children: [
                                              Icon(
                                                FontAwesomeIcons.locationPin,
                                                color: xColors.color1,
                                                size: sizeH * .055,
                                              ),
                                              Container(
                                                padding: EdgeInsets.only(top: 5),
                                                child: Text(
                                                  listHistory[i]['id'].toString(),
                                                  style: Theme.of(context).textTheme.titleLarge!
                                                      .copyWith(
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
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  spacing: 5,
                                                  children: [
                                                    Text(
                                                      'รหัสงาน',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleMedium!
                                                          .copyWith(fontWeight: FontWeight.bold),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        listHistory[i]['device_id'] ?? '',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .titleMedium!
                                                            .copyWith(
                                                              color: xColors.color1,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  spacing: 5,
                                                  children: [
                                                    Text(
                                                      'วันที่เริ่ม',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleMedium!
                                                          .copyWith(fontWeight: FontWeight.bold),
                                                    ),
                                                    Text(
                                                      listHistory[i]['set_at'] ?? '',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleMedium!
                                                          .copyWith(
                                                            color: xColors.color1,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  spacing: 5,
                                                  children: [
                                                    Text(
                                                      'วันที่เสร็จ',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleMedium!
                                                          .copyWith(fontWeight: FontWeight.bold),
                                                    ),
                                                    Text(
                                                      listHistory[i]['ended_at'] ?? '',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleMedium!
                                                          .copyWith(
                                                            color: xColors.color1,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                    ),
                                                  ],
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
                          );
                        },
                        error: (error, s) {
                          return Center(child: Text(error.toString()));
                        },
                        loading: () {
                          return Center(
                            child: CircularProgressIndicator(
                              strokeCap: StrokeCap.round,
                              color: xColors.color1,
                            ),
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
                    child: CircularProgressIndicator(
                      strokeCap: StrokeCap.round,
                      color: xColors.color1,
                    ),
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
