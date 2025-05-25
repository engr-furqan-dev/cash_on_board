import 'package:flutter/material.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  final Color backgroundColor;
  final double elevation;

  const CustomAppBar({
    Key? key,
    required this.title,
 
    this.backgroundColor = ColorUtils.primaryBlue,
    this.elevation = 2.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
     
      title: Center(
        child: Text(
          title,
          style: TextThemeUtils.appBarText(context),
        ),
      ),
      backgroundColor: backgroundColor,
      elevation: elevation,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}