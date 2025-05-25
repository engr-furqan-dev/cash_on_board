import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorUtils.bgcolor,
     
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  Center(
                          child: Text(
                            'About Us',
                            style: TextThemeUtils.largeText(context),
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                // Main Content Card
                AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    width: width,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: ColorUtils.backgroundWhite,
                      
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Logo or Icon
                        Center(
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: const Color(0xFFE5DBF6),
                            child: Icon(
                              Icons.info_outline,
                              size: 50,
                              color: ColorUtils.primaryBlue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // About Us Title
                        Text(
                          'Who We Are',
                          style: TextThemeUtils.headingText(context),
                        ),
                        const SizedBox(height: 12),

                        // Description
                        Text(
                          'Welcome to Cash On Board, your trusted platform for earning rewards through ads, referrals, and more. We are dedicated to providing a seamless and rewarding experience for our users.',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            color: ColorUtils.darkgrey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Mission Statement
                        Text(
                          'Our Mission',
                          style: TextThemeUtils.headingText(context),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'To empower users worldwide by offering innovative ways to earn and manage rewards securely and effortlessly.',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            color: ColorUtils.darkgrey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Contact Info
                        Text(
                          'Contact Us',
                          style: TextThemeUtils.headingText(context),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.email, color: ColorUtils.primaryBlue, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'support@cashonboard.com',
                              style: TextThemeUtils.mediumText(context)?.copyWith(
                                color: ColorUtils.darkgrey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.phone, color: ColorUtils.primaryBlue, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '+1 (123) 456-7890',
                              style: TextThemeUtils.mediumText(context)?.copyWith(
                                color: ColorUtils.darkgrey,
                              ),
                            ),
                          ],
                        ),
                      ],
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