import 'package:cash_on_board/utils/text_utils.dart';
import 'package:flutter/material.dart';

import '../../utils/color_utils.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isEnabled;
final TextStyle? textStyle;
  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.textStyle,
    this.isEnabled = true, 
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorUtils.primaryBlue,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          text,
        style: textStyle ?? TextThemeUtils.buttonText(context),
        ),
      ),
    );
  }
}