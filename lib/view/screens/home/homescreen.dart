import 'package:cash_on_board/controllers/ad_controller.dart';
import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/controllers/chekin_controller.dart';
import 'package:cash_on_board/controllers/popup_controller.dart';
import 'package:cash_on_board/models/user_model.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/currency_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:ui';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final AdController adController = Get.put(AdController());
  final authController = Get.find<AuthController>();
  final DailyCheckInController checkInController = Get.put(DailyCheckInController());
  final PopupController popupController = Get.put(PopupController());
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  UserModel? user;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _loadUserData();
  }

  Future<void> _loadUserData() async {
    user = await authController.getUserInfo();
    if (user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        popupController.showRandomPopup(user!);
      });
    }
    setState(() {});
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return SafeArea(

      child: Scaffold(
        backgroundColor: ColorUtils.bgcolor,
        body: user == null
            ? Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                  color: ColorUtils.primaryBlue,
                  backgroundColor: Colors.white,
                  displacement: 20,
                  strokeWidth: 2,
                  edgeOffset: 0,
                  // onRefresh is called when the user pulls down to refresh
          onRefresh: _loadUserData,
                  
                  child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
             padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: Column(
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome, ${user!.name}',
                                  style: TextThemeUtils.headingText(context),
                                ),
                                Text(
                                  'Balance: ${CurrencyUtils.formatCurrency(user!.balance, user!.currency)}',
                                  style: TextThemeUtils.smallText(context),
                                ),
                              ],
                            ),
                            CircleAvatar(
                              radius: 25,
                              backgroundImage: user!.profileImageUrl != null
                                  ? NetworkImage(user!.profileImageUrl!)
                                  : AssetImage('images/avatar.png') as ImageProvider,
                            ),
                          ],
                        ),
                        SizedBox(height: height * 0.03),
                                
                        // Logo and Title
                        Image.asset(
                          'images/fav.png',
                          height: height * 0.12,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Watch Ads & Earn Cash',
                          style: TextThemeUtils.largeText(context),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: height * 0.03),
                                
                        // Daily Check-In Section
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: ColorUtils.Gradientcolor2,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                'images/money.png',
                                height: height * 0.08,
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Daily Check-In',
                                      style: TextThemeUtils.headingText(context, color: Colors.white),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Day ${((user!.checkInStreak ?? 0) % 7) + 1}: Earn ${CurrencyUtils.formatCurrency(checkInController.checkInRewards[((user!.checkInStreak ?? 0) % 7)], user!.currency)}',
                                      style: TextThemeUtils.smallText(context, color: Colors.white70),
                                    ),
                                    SizedBox(height: 12),
                                    Obx(() => ElevatedButton(
                                          onPressed: checkInController.isCheckingIn.value
                                              ? null
                                              : () => checkInController.performCheckIn(user!),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: ColorUtils.green,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                          ),
                                          child: checkInController.isCheckingIn.value
                                              ? SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2,
                                                  ),
                                                )
                                              : Text(
                                                  'Claim Now',
                                                  style: TextThemeUtils.smallText(context, color: Colors.white),
                                                ),
                                        )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: height * 0.04),
                                
                        // Modern Ad Container
                        GestureDetector(
                          onTap: () => adController.showRewardedAd(user!),
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: Container(
                              width: double.infinity,
                              height: height * 0.25,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                gradient: LinearGradient(
                                  colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: ColorUtils.primaryBlue.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.play_circle_fill_rounded, size: 70, color: Colors.white),
                                  SizedBox(height: 10),
                                  Text(
                                    'Watch Ad',
                                    style: TextThemeUtils.largeText(context).copyWith(color: Colors.white),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Earn ${CurrencyUtils.formatCurrency(2.0, user!.currency)}',
                                    style: TextThemeUtils.smallText(context, color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ),
    );
    
  }
}
