import 'dart:ui';

import 'package:flutter/widgets.dart';

class ColorUtils {
  static const Color bgcolor = Color(0xFFF5F7FA);
  static const Color primaryBlue = Color(0xFF38B6FF);
  static const Color appBarBlue = Color(0xFF1E3A8A); // Added for app bar and buttons
  static const Color darkgrey = Color(0xFF545454);
  static const Color textGrey = Color(0xFF757575);
  static const Color lightGrey = Color(0xFFBDBDBD);
  static const Color green = Color(0xFF4CAF50);
  static const Color red = Color(0xFFF44336);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color light = Color(0xFFf5f5f5);
  
  
static const LinearGradient Gradientcolor = LinearGradient(
    colors: [
      Color(0xFF42A5F5), // Light blue
      Color(0xFF1976D2), // Darker blue
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient Gradientcolor2 = LinearGradient(
    colors: [
      Color(0xFFff0f00), // Light blue
      Color.fromARGB(255, 221, 203, 182), // Darker blue
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

}