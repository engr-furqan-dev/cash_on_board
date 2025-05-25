import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'color_utils.dart';

class TextThemeUtils {
  static TextStyle headingText(BuildContext context,{Color? color}) {
    return TextStyle(
      fontSize: MediaQuery.of(context).size.width * 0.05,
      fontWeight: FontWeight.bold,
      color: color ?? ColorUtils.darkgrey,
      letterSpacing: 1.2,
      fontFamily: GoogleFonts.poppins().fontFamily
      
    );
  }

  static TextStyle largeText(BuildContext context,{Color? color}) {
    return TextStyle(
      fontSize: MediaQuery.of(context).size.width * 0.08, 
      fontWeight: FontWeight.bold,
      color: color ?? ColorUtils.primaryBlue,
       fontFamily: GoogleFonts.poppins().fontFamily
  
    );
  }

  static TextStyle mediumText(BuildContext context, {Color? color}) {
    return TextStyle(
      fontSize: MediaQuery.of(context).size.width * 0.04, 
      fontWeight: FontWeight.w500,
      color: color ?? ColorUtils.darkgrey,
      fontFamily: GoogleFonts.poppins().fontFamily
    );
  }

  static TextStyle smallText(BuildContext context, {Color? color}) {
    return TextStyle(
      fontSize: MediaQuery.of(context).size.width * 0.035,
      fontWeight: FontWeight.normal,
      color: color ?? ColorUtils.textGrey,
      fontFamily: GoogleFonts.poppins().fontFamily
    );
  }

  static TextStyle appBarText(BuildContext context) {
    return TextStyle(
      fontSize: MediaQuery.of(context).size.width * 0.05, 
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: GoogleFonts.poppins().fontFamily
    );
  }

  static TextStyle buttonText(BuildContext context) {
    return TextStyle(
      fontSize: MediaQuery.of(context).size.width * 0.04, 
      fontWeight: FontWeight.w500,
      color: Colors.white,
      fontFamily: GoogleFonts.poppins().fontFamily
    );
  }
}