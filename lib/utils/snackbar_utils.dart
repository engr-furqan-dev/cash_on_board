import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';

class SnackBarUtils {
  static void showSuccess(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: ColorUtils.primaryBlue,
      colorText: Colors.white,
      borderRadius: 10,
      margin: const EdgeInsets.all(10),
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.check_circle, color: Colors.white),
      titleText: Text(
        title,
        style: TextThemeUtils.mediumText(Get.context!).copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      messageText: Text(
        message,
        style: TextThemeUtils.smallText(Get.context!).copyWith(
          color: Colors.white,
        ),
      ),
    );
  }

  static void showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: ColorUtils.red,
      colorText: Colors.white,
      borderRadius: 10,
      margin: const EdgeInsets.all(10),
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.error, color: Colors.white),
      titleText: Text(
        title,
        style: TextThemeUtils.mediumText(Get.context!).copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      messageText: Text(
        message,
        style: TextThemeUtils.smallText(Get.context!).copyWith(
          color: Colors.white,
        ),
      ),
    );
  }

  // static void showInfo(String title, String message) {
  //   Get.snackbar(
  //     title,
  //     message,
  //     snackPosition: SnackPosition.BOTTOM,
  //     backgroundColor: ColorUtils.primaryBlue,
  //     colorText: Colors.white,
  //     borderRadius: 10,
  //     margin: const EdgeInsets.all(10),
  //     duration: const Duration(seconds: 3),
  //     icon: const Icon(Icons.info, color: Colors.white),
  //     titleText: Text(
  //       title,
  //       style: TextThemeUtils.mediumText(Get.context!).copyWith(
  //         color: Colors.white,
  //         fontWeight: FontWeight.bold,
  //       ),
  //     ),
  //     messageText: Text(
  //       message,
  //       style: TextThemeUtils.smallText(Get.context!).copyWith(
  //         color: Colors.white,
  //       ),
  //     ),
  //   );
  // }
}