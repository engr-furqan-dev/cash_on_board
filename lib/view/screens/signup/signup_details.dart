import 'dart:io';
import 'package:cash_on_board/view/screens/login/login.dart';
import 'package:cash_on_board/view/widgets/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:country_picker/country_picker.dart';
import '../../../utils/color_utils.dart';
import '../../widgets/custom_button.dart';
import 'package:get/get.dart';
class SignUpDetailsScreen extends StatefulWidget {
  const SignUpDetailsScreen({Key? key}) : super(key: key);

  @override
  _SignUpDetailsScreenState createState() => _SignUpDetailsScreenState();
}

class _SignUpDetailsScreenState extends State<SignUpDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bankNameController = TextEditingController();
  final _accountHolderNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _promoCodeController = TextEditingController();
  File? _profileImage;
  Country? _selectedCountry;
  bool _isLoading = false;

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountHolderNameController.dispose();
    _accountNumberController.dispose();
    _promoCodeController.dispose();
    super.dispose();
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

  void _submitForm() async {
    if (_profileImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload a profile picture')),
      );
      return;
    }
    if (_selectedCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a country')),
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate a complete sign-up process
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign-up completed successfully!')),
      );
     Get.to(LoginScreen());
    }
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
                        'SIGN UP Details',
                        style: TextStyle(
                          color: ColorUtils.primaryBlue,
                          fontSize: width * 0.07,
                          fontWeight: FontWeight.bold,
                        ),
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
                            size: 40,
                            color: ColorUtils.textGrey,
                          )
                              : null,
                        ),
                      ),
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
                    SizedBox(height: height * 0.02),
                    GestureDetector(
                      onTap: () {
                        showCountryPicker(
                          context: context,
                          showPhoneCode: false,
                          onSelect: (Country country) {
                            setState(() {
                              _selectedCountry = country;
                            });
                          },
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: ColorUtils.textGrey),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedCountry == null
                                  ? 'SELECT COUNTRY'
                                  : _selectedCountry!.name,
                              style: TextStyle(
                                color: _selectedCountry == null
                                    ? ColorUtils.darkgrey
                                    : ColorUtils.darkgrey,
                                fontSize: width * 0.045,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    CustomTextField(
                      label: 'PROMO CODE (OPTIONAL)',
                      hintText: 'Enter promo code',
                      controller: _promoCodeController,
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
                    CustomButton(
                      text: 'COMPLETE SIGNUP',
                      onPressed: _submitForm,
                      isEnabled: !_isLoading,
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