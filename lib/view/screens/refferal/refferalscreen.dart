import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:cash_on_board/view/widgets/appbar.dart';
import 'package:cash_on_board/view/widgets/custom_container.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({Key? key}) : super(key: key);

  // Method to share the referral code
  void _shareReferralCode(String referralCode) {
    final shareText = 'Join our awesome reward app and earn rewards! '
        'Use my referral code: $referralCode to get started. '
        'Download the app now!'; // Customize the message as needed
    Share.share(
      shareText,
      subject: 'Invite to Join Reward App',
    );
  }

  @override
  Widget build(BuildContext context) {
    var controller = Get.put(AuthController());
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;  
    return SafeArea(
      child: Scaffold(
        backgroundColor: ColorUtils.bgcolor,
        // appBar: CustomAppBar(
        //   title: 'Refer & Earn',
        // ),
        body: Container(
          height: height,
          width: width,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                          'Refer & Earn',
                          style: TextThemeUtils.largeText(context),
                        ),
             Image.asset(
              'images/refrl.png',
              fit: BoxFit.cover,
              height: height*0.2,
              width: width*0.4,
            ),
              Text(
                          'Share your referral code with your',
                          style: TextThemeUtils.mediumText(context),
                        ),
                         Text(
                          ' friends and earn rewards.',
                          style: TextThemeUtils.mediumText(context),
                        ),
                        SizedBox(height: height*0.02,),
                         StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading referral code.',
                        style: TextThemeUtils.mediumText(context, color: Colors.red),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final data = snapshot.data?.data() as Map<String, dynamic>?;
                  final referralCode = data?['referralCode'] ?? 'N/A';
                            return Container(
                              height: height*0.07,
                              width: width*0.85,
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                                border: Border.all(
                                  color: ColorUtils.lightGrey,
                                ),
                                color: ColorUtils.light,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child:Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Row(
                                  children: [
                                    SizedBox(width: width*0.02,),
                                    Text(referralCode,
                                      style: TextThemeUtils.headingText(context),
                                    ),
                                    Spacer(),
                                    IconButton(
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(text: referralCode),
                                        ).then((_) {
                                          Get.snackbar(
                                            'Copied',
                                            'Referral code copied to clipboard.',
                                            backgroundColor: ColorUtils.green,
                                            colorText: Colors.white,
                                          );
                                        });
                                       
                                      },
                                      icon: const Icon(Icons.copy, color: ColorUtils.lightGrey),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        if (referralCode != 'N/A') {
                        _shareReferralCode(referralCode);
                      } else {
                        Get.snackbar('Error', 'Referral code not available.',
                            backgroundColor: ColorUtils.red, colorText: Colors.white);
                      }
                                      },
                                      icon: const Icon(Icons.share,color: ColorUtils.lightGrey),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                        ),

                        const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Text(
                      'Referred Users',
                      style: TextThemeUtils.headingText(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Show users who used this referral code
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: controller.getReferredUsers(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error fetching referred users.',
                          style: TextThemeUtils.mediumText(context, color: Colors.red),
                        ),
                      );
                    }

                    final referredUsers = snapshot.data ?? [];

                    if (referredUsers.isEmpty) {
                      return Center(
                        child: Text(
                          'No Referrel Users Found',
                          style: TextThemeUtils.mediumText(context),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: referredUsers.length,
                      itemBuilder: (context, index) {
                        final user = referredUsers[index];
                        final name = user['name'] ?? 'Unnamed';
                        final profileImageUrl = user['profileImageUrl'];

                        return _buildReferredUser(
                          context,
                          name: name,
                          profileImageUrl: profileImageUrl,
                        );
                      },
                    );
                  },
                ),
              ),
            
            
            ],)
          ),
        ),
      ),
    );
  }

  Widget _buildReferredUser(
    BuildContext context, {
    required String name,
    String? profileImageUrl,
  }) {
    return Container(
     padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: ColorUtils.backgroundWhite,
                            borderRadius: BorderRadius.circular(20),
                            
                          ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: profileImageUrl == null ? ColorUtils.appBarBlue : null,
            backgroundImage: profileImageUrl != null ? NetworkImage(profileImageUrl) : null,
            child: profileImageUrl == null
                ? const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 40,
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextThemeUtils.mediumText(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}