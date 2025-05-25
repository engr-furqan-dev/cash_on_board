import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:cash_on_board/view/screens/aboutus/about_us.dart';
import 'package:cash_on_board/view/screens/editprofile/edit_profile.dart';
import 'package:cash_on_board/view/screens/privacypolicy/privacy_policy.dart';
import 'package:cash_on_board/view/widgets/appbar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AuthController());
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        backgroundColor: ColorUtils.bgcolor,
        // appBar: CustomAppBar(
        //   title: 'Settings',
        // ),
        body: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ListView(
            children: [
               Center(
                 child: Text(
                            'My Profile',
                            style: TextThemeUtils.largeText(context), // Replace with a solid color
                          ),
               ),
               SizedBox(height: height * 0.02),
              StreamBuilder<DocumentSnapshot>(
                stream: controller.firebaseFirestore
                    .collection('users')
                    .doc(controller.auth.currentUser?.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Center(child: Text('Error loading user data'));
                  } else if (!snapshot.hasData || snapshot.data == null) {
                    return const Center(child: Text('No user data available'));
                  }

                  final userData = snapshot.data!;
                  return Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: ColorUtils.backgroundWhite,
                      borderRadius: BorderRadius.circular(20),
                     
                    ),
                    child: Column(
                      children: [
                        userData['profileImageUrl'] != null &&
            (userData['profileImageUrl'] as String).isNotEmpty
        ? CircleAvatar(
             radius: height * 0.08,
            backgroundImage: NetworkImage(userData['profileImageUrl']),
          )
        : CircleAvatar(
           radius: height * 0.08,
            child: Icon(Icons.person, size: 30),
          ),
                        
                        SizedBox(height: height * 0.02),
                        Text(
                          userData['name'] ?? 'NO User',
                          style: TextThemeUtils.headingText(context),
                        ),
                       
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              _buildSettingsItem(
                context, 
                Icons.edit, 
                'Edit Profile', 
                () => Get.to(EditProfileScreen())
              ),
              _buildSettingsItem(
                context, 
                Icons.privacy_tip, 
                'Privacy Policy', 
                () =>Get.to(
                  PrivacyPolicyScreen(),
                )
              ),
              _buildSettingsItem(
                context, 
                Icons.info, 
                'About Us', 
                () => Get.to(
                 AboutUsScreen(),
                )
              ),
              _buildSettingsItem(
                context, 
                Icons.logout, 
                'Logout', 
                () => controller.signOut()
              ),
              _buildSettingsItem(
                context, 
                Icons.delete, 
                'Delete Account',
                () => "controller.deleteAccount()"
               
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsItem(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    var width = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: EdgeInsets.all(width * 0.04), // Use dynamic padding
        decoration: BoxDecoration(
          color: ColorUtils.backgroundWhite,
          borderRadius: BorderRadius.circular(20),
          
        ),
        child: Row(
          children: [
            Icon(icon, color: ColorUtils.darkgrey),
            const SizedBox(width: 16),
            Expanded(  // Use expanded to make the title flexible
              child: Text(
                title,
                style: TextThemeUtils.mediumText(context),
                overflow: TextOverflow.ellipsis,  // Handle overflow gracefully
              ),
            ),
          ],
        ),
      ),
    );
  }
}
