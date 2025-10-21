import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:washlover_driver/page_route/controller.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  late Image image1;



  @override
  void initState() {
    super.initState();
    image1 = Image.asset("assets/images/logo.png",
      height: 200,
      width: 200,
      fit: BoxFit.contain,
      // cacheHeight: 100,
      // cacheWidth: 100,
      gaplessPlayback: true,);


  }

  @override
  void didChangeDependencies() {
    precacheImage(image1.image, context,);

    super.didChangeDependencies();
  }
  @override
  Widget build(BuildContext context) {
    double sizeH = MediaQuery.sizeOf(context).height;
    final getUserData = ref.watch(getUserDataProvider);
    return  Scaffold(
      body: Center(
          child:
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: [
              image1,

              Text(
                'WashLover Driver',
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: xColors.color1, fontWeight: FontWeight.normal,),
              ),
              SizedBox(
                height: sizeH *.05,
                width: sizeH *.05,
              ),
              if(!getUserData.isLoading)
                SizedBox(
                    height: sizeH *.05,
                  width: sizeH *.05,
                ),
              if(getUserData.isLoading)
                SizedBox(
                  height: sizeH *.05,
                  width: sizeH *.05,
                    child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: xColors.color1,strokeWidth: 5,)),
            ],
          ),
      ),
    );
  }
}
