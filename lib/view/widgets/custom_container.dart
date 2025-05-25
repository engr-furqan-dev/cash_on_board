import 'package:flutter/material.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';

class CustomContainer extends StatelessWidget {
  final String text1;
  final String text2;
  final String buttonText;
  final VoidCallback onButtonPressed;

  const CustomContainer({
    Key? key,
    required this.text1,
    required this.text2,
    required this.buttonText,
    required this.onButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorUtils.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            text1,
            style: TextThemeUtils.mediumText(context),
          ),
          const SizedBox(height: 6),
          Text(
            text2,
            style: TextThemeUtils.largeText(context),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onButtonPressed,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
               gradient: ColorUtils.Gradientcolor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  buttonText,
                  style: TextThemeUtils.buttonText(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}