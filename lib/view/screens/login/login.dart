import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:cash_on_board/view/screens/signup/signup.dart';
import 'package:cash_on_board/view/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final controller = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorUtils.backgroundWhite,
        body: Container(
          height: height,
          width: width,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: height * 0.09),
                    Center(
                      child: Text(
                        'Log in',
                        style: TextThemeUtils.largeText(context),
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    Center(
                      child: Text(
                        'Welcome back! Sign in using your phone number to continue.',
                        style: TextThemeUtils.mediumText(context),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: height * 0.03),
                    IntlPhoneField(
                      controller: controller.phoneController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'Enter your phone number',
                        border: OutlineInputBorder(),
                      ),
                      initialCountryCode: 'PK',
                      onChanged: (phone) {
                        controller.selectedCountryCode.value = phone.countryCode;
                      },
                      validator: (phone) {
                        if (phone == null || phone.number.isEmpty) {
                          return 'Please enter your phone number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: height * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextThemeUtils.mediumText(context),
                        ),
                        GestureDetector(
                          onTap: () => Get.to(const SignUpScreen()),
                          child: Text(
                            'Sign Up',
                            style: TextThemeUtils.mediumText(context).copyWith(
                              color: ColorUtils.primaryBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.03),
                    Obx(
                      () => CustomButton(
                        text: 'Send OTP',
                        isEnabled: !controller.isLoading.value,
                        textStyle: TextThemeUtils.buttonText(context),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            final phoneNumber = '${controller.selectedCountryCode.value}${controller.phoneController.text}';
                            controller.loginWithPhone(phoneNumber);
                          }
                        },
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}