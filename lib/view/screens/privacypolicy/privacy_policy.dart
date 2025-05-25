import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
                    'Privacy Policy',
                    style: TextThemeUtils.largeText(context),
                  ),
                ),
                // Main Content Card
                AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    width: width,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: ColorUtils.backgroundWhite,
                      borderRadius: BorderRadius.circular(20),
                     
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                       
                         SizedBox(height: height*0.02),

                        // Introduction
                        Text(
                          '1. Introduction',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'At Cash On Board, we are committed to protecting your privacy. This Privacy Policy explains how we collect, use, and safeguard your personal information.',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            color: ColorUtils.darkgrey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Data Collection
                        Text(
                          '2. Information We Collect',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Personal Information: Name, email, and bank details (for withdrawals).\n'
                          '• Usage Data: Information about how you interact with our app.\n'
                          '• Device Information: Device type, operating system, and IP address.',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            color: ColorUtils.darkgrey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Data Usage
                        Text(
                          '3. How We Use Your Information',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• To provide and improve our services.\n'
                          '• To process withdrawals and rewards.\n'
                          '• To communicate with you about updates and promotions.',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            color: ColorUtils.darkgrey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Data Sharing
                        Text(
                          '4. Data Sharing',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'We do not sell your personal information. We may share data with:\n'
                          '• Service providers for payment processing.\n'
                          '• Legal authorities when required by law.',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            color: ColorUtils.darkgrey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Contact
                        Text(
                          '5. Contact Us',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'If you have questions about this Privacy Policy, contact us at support@cashonboard.com.',
                          style: TextThemeUtils.mediumText(context)?.copyWith(
                            color: ColorUtils.darkgrey,
                            height: 1.5,
                          ),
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