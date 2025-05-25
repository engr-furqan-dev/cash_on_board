import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cash_on_board/models/user_model.dart';
import 'package:cash_on_board/controllers/ad_controller.dart';

class PopupController extends GetxController {
  static PopupController get instance => Get.find();
  final AdController adController = Get.find();
  RxInt currentPopupIndex = 0.obs;
  final Random _random = Random();

  final List<Map<String, dynamic>> popupStyles = [
    {
      'title': 'Lucky Spin!',
      'message': 'Spin now for a chance to win 2 cash!',
      'color': Color(0xFFFF6B6B),
      'image': 'images/spin.png',
      'gradient': LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)]),
    },
    {
      'title': 'Treasure Chest!',
      'message': 'Open the chest for 2 cash reward!',
      'color': Color(0xFF4ECDC4),
      'image': 'images/chest.png',
      'gradient': LinearGradient(colors: [Color(0xFF4ECDC4), Color(0xFF45B7D1)]),
    },
    {
      'title': 'Golden Ticket!',
      'message': 'Claim your 2 cash bonus now!',
      'color': Color(0xFFFFD700),
      'image': 'images/ticket.png',
      'gradient': LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFB800)]),
    },
    {
      'title': 'Magic Box!',
      'message': 'Unlock 2 cash with one tap!',
      'color': Color(0xFF9B59B6),
      'image': 'images/chest.png',
      'gradient': LinearGradient(colors: [Color(0xFF9B59B6), Color(0xFF8E44AD)]),
    },
    {
      'title': 'Daily Bonus!',
      'message': 'Watch now for 2 cash!',
      'color': Color(0xFF3498DB),
      'image': 'images/bonus.png',
      'gradient': LinearGradient(colors: [Color(0xFF3498DB), Color(0xFF2980B9)]),
    },
    {
      'title': 'Lucky Star!',
      'message': 'Tap to claim 2 cash reward!',
      'color': Color(0xFFF1C40F),
      'image': 'images/fav.png',
      'gradient': LinearGradient(colors: [Color(0xFFF1C40F), Color(0xFFF39C12)]),
    },
    {
      'title': 'Gift Box!',
      'message': 'Unwrap your 2 cash gift!',
      'color': Color(0xFFE74C3C),
      'image': 'images/gift.png',
      'gradient': LinearGradient(colors: [Color(0xFFE74C3C), Color(0xFFC0392B)]),
    },
    {
      'title': 'Cash Drop!',
      'message': 'Grab your 2 cash now!',
      'color': Color(0xFF2ECC71),
      'image': 'images/money.png',
      'gradient': LinearGradient(colors: [Color(0xFF2ECC71), Color(0xFF27AE60)]),
    },
  ];

  void showRandomPopup(UserModel user) {
    currentPopupIndex.value = _random.nextInt(popupStyles.length);
    Get.dialog(
      PopupDialog(
        style: popupStyles[currentPopupIndex.value],
        onClaim: () => adController.showRewardedAd(user),
      ),
      barrierDismissible: true,
    );
  }
}

class PopupDialog extends StatelessWidget {
  final Map<String, dynamic> style;
  final VoidCallback onClaim;

  const PopupDialog({required this.style, required this.onClaim});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          gradient: style['gradient'],
          borderRadius: BorderRadius.circular(20),
        ),
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              style['image'],
              height: 100,
              width: 100,
            ),
            SizedBox(height: 16),
            Text(
              style['title'],
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              style['message'],
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.back();
                onClaim();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: style['color'],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
              child: Text(
                'Claim Now',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}