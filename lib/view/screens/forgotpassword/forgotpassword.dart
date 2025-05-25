// import 'package:cash_on_board/controllers/auth_controller.dart';
// import 'package:cash_on_board/view/widgets/custom_textfield.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:get/state_manager.dart';
// import '../../../utils/color_utils.dart';
// import '../../../utils/text_utils.dart';
// import '../../widgets/custom_button.dart';

// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({Key? key}) : super(key: key);

//   @override
//   _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
// }

// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
//   var controller = Get.put(AuthController());
//   final _formKey = GlobalKey<FormState>();
//   final emailController = TextEditingController();
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     emailController.dispose();
//     super.dispose();
//   }

//   void _submitForm() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() {
//         _isLoading = true;
//       });

//       // Simulate sending a password reset email
//       await Future.delayed(const Duration(seconds: 1));

//       setState(() {
//         _isLoading = false;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Password reset link sent!')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     var height = MediaQuery.of(context).size.height;
//     var width = MediaQuery.of(context).size.width;
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: ColorUtils.backgroundWhite,
//         appBar: AppBar(
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () => Navigator.pop(context),
//           ),
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//         ),
//         body: Container(
//           height: height,
//           width: width,
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0),
//             child: Form(
//               key: _formKey,
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SizedBox(height: height * 0.02),
//                     Center(
//                       child: Text(
//                         'FORGOT PASSWORD?',
//                         style: TextThemeUtils.largeText(context).copyWith(
//                           color: ColorUtils.primaryBlue,
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: height * 0.02),
//                     Center(
//                       child: Text(
//                         'Enter your email address and we’ll send you a link to reset your password',
//                         style: TextThemeUtils.mediumText(context),
//                         textAlign: TextAlign.center,
//                       ),
//                     ),
//                     SizedBox(height: height * 0.03),
//                     CustomTextField(
//                       label: 'YOUR EMAIL',
//                       hintText: 'Enter your email',
//                       controller: emailController,
//                       keyboardType: TextInputType.emailAddress,
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Please enter your email';
//                         }
//                         if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
//                             .hasMatch(value)) {
//                           return 'Please enter a valid email';
//                         }
//                         return null;
//                       },
//                     ),
//                     SizedBox(height: height * 0.03),
//                     CustomButton(
//                       text: 'Reset',
//                       textStyle: TextThemeUtils.buttonText(context),
//                       onPressed: () {
//                         if (_formKey.currentState!.validate()) {
//                           controller.resetPassword(emailController.text);
//                         }
//                       },
//                       isEnabled: !_isLoading,
//                     ),
//                     SizedBox(height: height * 0.02),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }