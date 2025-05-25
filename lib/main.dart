import 'package:cash_on_board/utils/share_prefs.dart';
import 'package:cash_on_board/view/screens/signup/signup.dart';
import 'package:cash_on_board/view/screens/splashscreen/splashscreen.dart';
import 'package:cash_on_board/view/screens/bottombar/bottombar.dart';
import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/controllers/ad_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/withdraw_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await MobileAds.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> _getLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cash on Board',
      initialBinding: BindingsBuilder(() {
        Get.put(AuthController());
        Get.put(AdController()); 
        Get.put(WithdrawController());
        
      }),
   
      home: FutureBuilder<bool>(
        future: _getLoginStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const CircularProgressIndicator();
          } else if (snapshot.hasData && snapshot.data == true) {
            return const BottomBar();
          } else {
            return const Splashscreen();
          }
        },
      ),
    );
  }
}
