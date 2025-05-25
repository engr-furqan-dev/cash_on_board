import 'dart:io';
import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/models/user_model.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/snackbar_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:cash_on_board/view/widgets/appbar.dart';
import 'package:cash_on_board/view/widgets/custom_button.dart';
import 'package:cash_on_board/view/widgets/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountHolderNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  File? _profileImage;

  bool _isLoading = false;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });
    final user = await authController.getUserInfo();
    if (user != null) {
      setState(() {
        _user = user;
        _nameController.text = user.name;
        _bankNameController.text = user.bankName ?? '';
        _accountHolderNameController.text = user.accountholderName ?? '';
        _accountNumberController.text = user.accountNumber ?? '';
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
      Get.snackbar('Error', 'Failed to load user data',
          backgroundColor: Colors.red, colorText: Colors.white);
      Get.back();
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      try {
        await authController.updateProfile(
          name: _nameController.text,
          profileImage: _profileImage,
          bankName: _bankNameController.text,
          accountHolderName: _accountHolderNameController.text,
          accountNumber: _accountNumberController.text,
        );
        setState(() {
          _isLoading = false;
        });
      //  SnackBarUtils.showSuccess(
      //     'Profile Updated',
      //     'Your profile has been updated successfully',
      //   );
        await Future.delayed(const Duration(seconds: 2)); // Delay to show snackbar
        Get.back();
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        // Error is handled in AuthController's updateProfile
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        backgroundColor: ColorUtils.bgcolor,
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _user == null
                ? const Center(child: Text('Loading user data...'))
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                'Edit Profile',
                                style: TextThemeUtils.largeText(context),
                              ),
                            ),
                            SizedBox(height: height * 0.02),
                            Center(
                              child: GestureDetector(
                                onTap: _pickImage,
                                child: Stack(
                                  children: [
                                    Container(
                                      width: width * 0.3,
                                      height: width * 0.3,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.grey[200],
                                        image: _profileImage != null
                                            ? DecorationImage(
                                                image: FileImage(_profileImage!),
                                                fit: BoxFit.cover,
                                              )
                                            : (_user!.profileImageUrl != null
                                                ? DecorationImage(
                                                    image: NetworkImage(_user!.profileImageUrl!),
                                                    fit: BoxFit.cover,
                                                  )
                                                : null),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.1),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: _profileImage == null && _user!.profileImageUrl == null
                                          ? const Icon(
                                              Icons.person,
                                              color: ColorUtils.textGrey,
                                              size: 60,
                                            )
                                          : null,
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: ColorUtils.appBarBlue,
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: height * 0.03),
                            Text(
                              'Personal Information',
                              style: TextThemeUtils.headingText(context),
                            ),
                            SizedBox(height: height * 0.02),
                            CustomTextField(
                              label: 'NAME',
                              hintText: 'Enter your name',
                              controller: _nameController,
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
                            SizedBox(height: height * 0.02),
                            Text(
                              'Bank Details',
                              style: TextThemeUtils.headingText(context),
                            ),
                            SizedBox(height: height * 0.02),
                            CustomTextField(
                              label: 'BANK NAME',
                              hintText: 'Enter bank name',
                              controller: _bankNameController,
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
                              controller: _accountHolderNameController,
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
                              controller: _accountNumberController,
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
                            SizedBox(height: height * 0.04),
                            CustomButton(
                              text: 'Update Profile',
                              onPressed: _submitForm,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankNameController.dispose();
    _accountHolderNameController.dispose();
    _accountNumberController.dispose();
    super.dispose();
  }
}