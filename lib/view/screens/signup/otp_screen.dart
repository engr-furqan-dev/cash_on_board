import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:cash_on_board/view/widgets/custom_button.dart';
import 'package:cash_on_board/view/widgets/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class OTPScreen extends StatefulWidget {
  final String phoneNumber;
  final bool isLogin;

  const OTPScreen({Key? key, required this.phoneNumber, this.isLogin = false}) : super(key: key);

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();
  

    return SafeArea(
      child: Scaffold(
        backgroundColor: ColorUtils.backgroundWhite,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.09),
                Center(
                  child: Text(
                    'Verify OTP',
                    style: TextThemeUtils.largeText(context),
                  ),
                ),
                SizedBox(height: 16),
                Center(
                  child: Text(
                    'Enter the OTP sent to ${widget.phoneNumber}',
                    style: TextThemeUtils.mediumText(context),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 24),
                CustomTextField(
                  label: 'OTP',
                  hintText: 'Enter 6-digit OTP',
                  controller: controller.otpController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the OTP';
                    }
                    if (value.length != 6) {
                      return 'OTP must be 6 digits';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Didn't receive OTP? ",
                      style: TextThemeUtils.mediumText(context),
                    ),
                    GestureDetector(
                      onTap: () => controller.resendOTP(widget.phoneNumber),
                      child: Text(
                        'Resend OTP',
                        style: TextThemeUtils.mediumText(context).copyWith(
                          color: ColorUtils.primaryBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                Obx(
                  () => CustomButton(
                    text: 'Verify OTP',
                    isEnabled: !controller.isLoading.value,
                    textStyle: TextThemeUtils.buttonText(context),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        if (widget.isLogin) {
                          controller.verifyLoginOTP(controller.otpController.text, widget.phoneNumber);
                        } else {
                          controller.verifyOTP(controller.otpController.text, widget.phoneNumber);
                        }
                      }
                    },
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