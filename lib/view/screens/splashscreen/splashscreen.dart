import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/view/screens/bottombar/bottombar.dart';
import 'package:cash_on_board/view/screens/login/login.dart';
import 'package:cash_on_board/view/screens/onboard/onboard.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/color_utils.dart';
import 'package:get/get.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> with SingleTickerProviderStateMixin {
 
  @override
 
   @override
  void initState() {
    super.initState();
 
     Future.delayed(const Duration(seconds: 2), () {
      Get.to(() => const OnboardingScreen(), transition: Transition.rightToLeft);
    });
  }

  void getdatafromSF() async {
    print('Inside getdatafromSF');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var value = prefs.getString('uid');
    print('UID from SharedPreferences: $value');

    if (value != null) {
      StaticData.uid = value;
      print('UID is not null. Navigating to HomeScreen');
      Get.to(() => const BottomBar(), transition: Transition.zoom);
    } else {
      print('uid is null. Navigating to LoginScreen');
      Get.to(() => const LoginScreen(), transition: Transition.zoom);
    }
  }
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        backgroundColor: ColorUtils.backgroundWhite,
        body: Center(
      child:Image.asset(
            'images/cash.png',
            fit: BoxFit.cover,
            height: height*0.25,
            width: width*0.5,
          )
       
        ),
      ),
    );
  }
}