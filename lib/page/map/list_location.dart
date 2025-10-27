import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:washlover_driver/page/map/controller.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class ListLocation extends ConsumerStatefulWidget {
  ScrollController scrollController;

  ListLocation(this.scrollController, {super.key});

  @override
  ConsumerState<ListLocation> createState() => _ListLocationState();
}

class _ListLocationState extends ConsumerState<ListLocation> {
  TextEditingController txtController = TextEditingController();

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

    final listLocation = ref.watch(listLocationProvider);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      // The map container height is set to 75% of the screen height for the sheet effect
      child: CustomScrollView(
        // shrinkWrap: true,
        controller: widget.scrollController,

        slivers: [
          // SliverToBoxAdapter(
          //   child: Column(
          //     children: [
          //       Center(
          //         child: Container(
          //           decoration: BoxDecoration(color: xColors.color1, borderRadius: const BorderRadius.all(Radius.circular(10))),
          //           height: 4,
          //           width: sizeH * .1,
          //           margin: const EdgeInsets.symmetric(vertical: 10),
          //         ),
          //       ),
          //       Text(
          //           'ตำแหน่งบนแผนที่',
          //           style: Theme.of(context).textTheme.titleMedium!.copyWith(color: xColors.color1, fontWeight: FontWeight.bold, height: 1),
          //         ),
          //     ],
          //   ),
          //
          // ),
          SliverAppBar(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.vertical(top: Radius.circular(25)),
              side: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            backgroundColor: CupertinoColors.extraLightBackgroundGray,
            title: Text(
              'ตำแหน่งบนแผนที่',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: xColors.color1,
                fontWeight: FontWeight.bold,
                height: 1,
              ),
            ),
            primary: false,
            pinned: true,
            centerTitle: false,
            elevation: 10,
          ),

          SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  spacing: 10,
                  children: [
                    for (int i = 0; i < listLocation.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          spacing: 10,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  listLocation[i]['name'],
                                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    height: 1,
                                  ),
                                ),
                                Text(
                                  NumberFormat('#,##0.00').format(listLocation[i]['distance']) +
                                      ' Km.',
                                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.normal,
                                    height: 1,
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
            ],
          ),
        ],
      ),
    );
  }
}
