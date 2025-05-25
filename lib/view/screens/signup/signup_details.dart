import 'dart:io';
import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:cash_on_board/view/widgets/custom_button.dart';
import 'package:cash_on_board/view/widgets/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class SignUpDetailsScreen extends StatefulWidget {
  final String phoneNumber;

  const SignUpDetailsScreen({Key? key, required this.phoneNumber}) : super(key: key);

  @override
  _SignUpDetailsScreenState createState() => _SignUpDetailsScreenState();
}

class _SignUpDetailsScreenState extends State<SignUpDetailsScreen> {
  final controller = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();
  File? _profileImage;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
        controller.tempProfileImage = _profileImage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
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
                        'SIGN UP DETAILS',
                        style: TextThemeUtils.largeText(context),
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    Center(
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: width * 0.3,
                          height: height * 0.15,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[200],
                            image: _profileImage != null
                                ? DecorationImage(
                                    image: FileImage(_profileImage!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _profileImage == null
                              ? const Icon(
                                  Icons.camera_alt,
                                  color: ColorUtils.textGrey,
                                  size: 40,
                                )
                              : null,
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    CustomTextField(
                      label: 'YOUR NAME',
                      hintText: 'Enter your name',
                      controller: controller.nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
                        if (value.length < 2) {
                          return 'Name must be at least 2 characters long';
                        }
                        return null;
                      },
                    ),
                    CustomTextField(
                      label: 'BANK NAME',
                      hintText: 'Enter bank name',
                      controller: controller.bankNameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter bank name';
                        }
                        return null;
                      },
                    ),
                    CustomTextField(
                      label: 'ACCOUNT HOLDER NAME',
                      hintText: 'Enter account holder name',
                      controller: controller.accountHolderNameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter account holder name';
                        }
                        return null;
                      },
                    ),
                    CustomTextField(
                      label: 'ACCOUNT NUMBER',
                      hintText: 'Enter account number',
                      controller: controller.accountNumberController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter account number';
                        }
                        if (!RegExp(r'^\d+$').hasMatch(value)) {
                          return 'Account number must contain only digits';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: height * 0.02),
                    CustomTextField(
                      label: 'PROMO CODE (OPTIONAL)',
                      hintText: 'Enter promo code',
                      controller: controller.referCodeController,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (value.length < 4) {
                            return 'Promo code must be at least 4 characters';
                          }
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: height * 0.02),
                    Obx(
                      () => CustomButton(
                        text: 'COMPLETE SIGNUP',
                        isEnabled: !controller.isLoading.value,
                        textStyle: TextThemeUtils.buttonText(context),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            controller.signUp(
                              phoneNumber: widget.phoneNumber,
                              image: _profileImage,
                            );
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