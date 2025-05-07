import 'package:cash_on_board/view/screens/signup/signup.dart';
import 'package:flutter/material.dart';
import 'package:cash_on_board/view/widgets/custom_button.dart';
import 'package:cash_on_board/view/widgets/custom_textfield.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:get/get.dart';

import '../bottombar/bottombar.dart';
import '../forgotpassword/forgotpassword.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      Get.to(BottomBar());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged in successfully!')),

      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        backgroundColor: ColorUtils.backgroundWhite,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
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
                    SizedBox(height: height * 0.02),
                    Center(
                      child: Text(
                        'Log in to SemaNow',
                        style: TextStyle(
                          color: ColorUtils.primaryBlue,
                          fontSize: width * 0.07,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Center(
                      child: Text(
                        'Welcome back! Sign in using your social account or email to continue.',
                        style: TextStyle(
                          color: ColorUtils.darkgrey,
                          fontSize: width * 0.04,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: height * 0.025),
                    CustomTextField(
                      label: 'YOUR EMAIL',
                      hintText: 'Enter your email',
                      controller: _emailController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.emailAddress,
                    ),
                    CustomTextField(
                      label: 'PASSWORD',
                      hintText: 'Enter your password',
                      controller: _passwordController,
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters long';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: height * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Don\'t have an account? ',
                          style: TextStyle(
                            fontSize: width * 0.037,
                            color: ColorUtils.textGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                           Get.to(SignUpScreen());
                          },
                          child: Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: width * 0.037,
                              color: ColorUtils.primaryBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.03),
                    CustomButton(
                      text: 'Log in',
                      onPressed: _submitForm,
                    ),
                    SizedBox(height: height * 0.02),
                    Center(
                      child: InkWell(
                        onTap: () {
                        Get.to(ForgotPasswordScreen());
                        },
                        child: Text(
                          'Forgot password?',
                          style: TextStyle(
                            fontSize: width * 0.037,
                            color: ColorUtils.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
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