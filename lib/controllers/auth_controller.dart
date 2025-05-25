import 'dart:io';
import 'package:cash_on_board/view/screens/bottombar/bottombar.dart';
import 'package:cash_on_board/view/screens/login/login.dart';
import 'package:cash_on_board/view/screens/signup/otp_screen.dart';
import 'package:cash_on_board/view/screens/signup/signup_details.dart';
import 'package:cash_on_board/view/screens/splashscreen/splashscreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/user_model.dart';
import '../utils/currency_utils.dart';
import '../utils/snackbar_utils.dart';

class AuthController extends GetxController {
  static AuthController get instance => Get.find();
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
 FirebaseFirestore get firebaseFirestore => FirebaseFirestore.instance;
  // Text Controllers
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final nameController = TextEditingController();
  final bankNameController = TextEditingController();
  final accountHolderNameController = TextEditingController();
  final accountNumberController = TextEditingController();
  final referCodeController = TextEditingController();

  RxBool isLoading = false.obs;
  RxString verificationId = ''.obs;
  RxString selectedCountryCode = '+92'.obs;

  // Store temporary user data during signup
  PhoneNumber? tempPhoneNumber;
  File? tempProfileImage;

  Future<String> _uploadProfileImage(String uid, File image) async {
    try {
      final ref = _storage.ref().child('profile_images/$uid.jpg');
      await ref.putFile(image);
      return await ref.getDownloadURL();
    } catch (e) {
      throw 'Failed to upload profile image';
    }
  }

  /// Start Phone Number Verification
  Future<void> startPhoneVerification(String phoneNumber, BuildContext context) async {
    isLoading.value = true;
    try {
      await auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await auth.signInWithCredential(credential);
          isLoading.value = false;
        },
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          String message = 'Verification failed. Please try again.';
          if (e.code == 'invalid-phone-number') {
            message = 'Invalid phone number format.';
          } else if (e.code == 'too-many-requests') {
            message = 'Too many attempts. Please try again later.';
          }
          SnackBarUtils.showError('Error', message);
        },
        codeSent: (String verId, int? resendToken) {
          verificationId.value = verId;
          isLoading.value = false;
          SnackBarUtils.showSuccess('Success', 'OTP sent to $phoneNumber');
          Get.to(() => OTPScreen(phoneNumber: phoneNumber));
        },
        codeAutoRetrievalTimeout: (String verId) {
          verificationId.value = verId;
          isLoading.value = false;
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      isLoading.value = false;
      SnackBarUtils.showError('Error', 'Failed to send OTP: $e');
    }
  }

  /// Verify OTP
  Future<void> verifyOTP(String otp, String phoneNumber) async {
    isLoading.value = true;
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: otp,
      );
      await auth.signInWithCredential(credential);
      isLoading.value = false;
      tempPhoneNumber = PhoneNumber(
        number: phoneNumber,
        countryCode: selectedCountryCode.value,
        countryISOCode: CurrencyUtils.countryCodeMap[selectedCountryCode.value]?['country'] ?? 'PK',
      );
      Get.to(() => SignUpDetailsScreen(phoneNumber: phoneNumber));
    } catch (e) {
      isLoading.value = false;
      SnackBarUtils.showError('Error', 'Invalid OTP. Please try again.');
    }
  }

  /// Resend OTP
  Future<void> resendOTP(String phoneNumber) async {
    isLoading.value = true;
    try {
      await auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await auth.signInWithCredential(credential);
          isLoading.value = false;
          Get.to(() => SignUpDetailsScreen(phoneNumber: phoneNumber));
        },
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          String message = 'Failed to resend OTP. Please try again.';
          if (e.code == 'invalid-phone-number') {
            message = 'Invalid phone number format.';
          }
          SnackBarUtils.showError('Error', message);
        },
        codeSent: (String verId, int? resendToken) {
          verificationId.value = verId;
          isLoading.value = false;
          SnackBarUtils.showSuccess('Success', 'OTP resent to $phoneNumber');
        },
        codeAutoRetrievalTimeout: (String verId) {
          verificationId.value = verId;
          isLoading.value = false;
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      isLoading.value = false;
      SnackBarUtils.showError('Error', 'Failed to resend OTP: $e');
    }
  }

  /// Sign Up Function
  Future<void> signUp({required String phoneNumber, File? image}) async {
    isLoading.value = true;
    try {
      final uid = auth.currentUser!.uid;
      final country = CurrencyUtils.getCountryFromCode(selectedCountryCode.value);
      final currency = CurrencyUtils.getCurrencyForCountry(selectedCountryCode.value);
      double initialBalance = 100.0;

      // Handle referral bonus
      if (referCodeController.text.trim().isNotEmpty) {
        final refSnapshot = await _firestore
            .collection('users')
            .where('referralCode', isEqualTo: referCodeController.text.trim())
            .get();

        if (refSnapshot.docs.isEmpty) {
          throw 'Invalid referral code.';
        }

        final referrerUid = refSnapshot.docs.first.id;
        final referrerDoc = refSnapshot.docs.first.data();
        initialBalance += 50.0;

        await _firestore.collection('users').doc(referrerUid).update({
          'balance': FieldValue.increment(10.0),
          'referredUsers': FieldValue.arrayUnion([
            {
              'uid': uid,
              'name': nameController.text.trim(),
              'profileImageUrl': image != null ? await _uploadProfileImage(uid, image) : null,
            }
          ])
        });

        await _firestore.collection('earnings').add({
          'userId': referrerUid,
          'amount': 10.0,
          'type': 'referral',
          'currency': currency,
          'createdAt': Timestamp.now(),
        });
      }

      // Generate referral code
      String referralCode = Uuid().v4().substring(0, 8).toUpperCase();
      while ((await _firestore
              .collection('users')
              .where('referralCode', isEqualTo: referralCode)
              .get())
          .docs
          .isNotEmpty) {
        referralCode = Uuid().v4().substring(0, 8).toUpperCase();
      }

      // Upload profile image
      String? imageUrl;
      if (image != null) {
        imageUrl = await _uploadProfileImage(uid, image);
      }

      // Create UserModel
      UserModel user = UserModel(
        uid: uid,
        name: nameController.text,
        phoneNumber: phoneNumber,
        profileImageUrl: imageUrl,
        bankName: bankNameController.text,
        accountholderName: accountHolderNameController.text,
        accountNumber: accountNumberController.text,
        country: country,
        referralCode: referralCode,
        balance: initialBalance,
        currency: currency,
        referredUsers: [],
        adHistory: {},
        createdAt: Timestamp.now(),
      );

      // Save to Firestore
      await _firestore.collection('users').doc(uid).set(user.toMap());

      // Save earnings
      await _firestore.collection('earnings').add({
        'userId': uid,
        'amount': 100.0,
        'type': 'signup',
        'currency': currency,
        'createdAt': Timestamp.now(),
      });

      if (referCodeController.text.trim().isNotEmpty) {
        await _firestore.collection('earnings').add({
          'userId': uid,
          'amount': 50.0,
          'type': 'referral',
          'currency': currency,
          'createdAt': Timestamp.now(),
        });
      }

      isLoading.value = false;
      clearControllers();
      StaticData.uid = user.uid;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      Get.offAll(() => const BottomBar());
      SnackBarUtils.showSuccess('Success', 'Account created successfully!');
    } catch (e) {
      isLoading.value = false;
      SnackBarUtils.showError('Error', e.toString().replaceAll('Exception: ', ''));
      debugPrint('Exception: $e');
    }
  }

  /// Login with Phone Number
  Future<void> loginWithPhone(String phoneNumber) async {
    isLoading.value = true;
    try {
      await auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await auth.signInWithCredential(credential);
          isLoading.value = false;
          final user = auth.currentUser!;
          StaticData.uid = user.uid;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedIn', true);
          Get.offAll(() => const BottomBar());
          SnackBarUtils.showSuccess('Login Success', 'Welcome back!');
        },
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          String message = 'Login failed. Please try again.';
          if (e.code == 'invalid-phone-number') {
            message = 'Invalid phone number format.';
          }
          SnackBarUtils.showError('Error', message);
        },
        codeSent: (String verId, int? resendToken) {
          verificationId.value = verId;
          isLoading.value = false;
          Get.to(() => OTPScreen(phoneNumber: phoneNumber, isLogin: true));
        },
        codeAutoRetrievalTimeout: (String verId) {
          verificationId.value = verId;
          isLoading.value = false;
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      isLoading.value = false;
      SnackBarUtils.showError('Error', 'Failed to login: $e');
    }
  }

  /// Verify OTP for Login
  Future<void> verifyLoginOTP(String otp, String phoneNumber) async {
    isLoading.value = true;
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: otp,
      );
      await auth.signInWithCredential(credential);
      isLoading.value = false;
      final user = auth.currentUser!;
      StaticData.uid = user.uid;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      Get.offAll(() => const BottomBar());
      SnackBarUtils.showSuccess('Login Success', 'Welcome back!');
    } catch (e) {
      isLoading.value = false;
      SnackBarUtils.showError('Error', 'Invalid OTP. Please try again.');
    }
  }

  /// Clear Controllers
  void clearControllers() {
    phoneController.clear();
    otpController.clear();
    nameController.clear();
    bankNameController.clear();
    accountHolderNameController.clear();
    accountNumberController.clear();
    referCodeController.clear();
    tempPhoneNumber = null;
    tempProfileImage = null;
  }

  /// Update Profile
  Future<void> updateProfile({
    required String name,
    File? profileImage,
    required String bankName,
    required String accountHolderName,
    required String accountNumber,
  }) async {
    try {
      isLoading.value = true;

      final uid = auth.currentUser?.uid;
      if (uid == null) {
        SnackBarUtils.showError('Error', 'User not logged in.');
        return;
      }

      // Upload profile image if provided
      String? imageUrl;
      if (profileImage != null) {
        imageUrl = await _uploadProfileImage(uid, profileImage);
      }

      // Prepare user update data
      final updateData = {
        'name': name.trim(),
        'bankName': bankName.trim(),
        'accountholderName': accountHolderName.trim(),
        'accountNumber': accountNumber.trim(),
        if (imageUrl != null) 'profileImageUrl': imageUrl,
      };

      // Update user document
      await _firestore.collection('users').doc(uid).update(updateData);

      // Update referredUsers in referrers' documents
      final allUsersSnapshot = await _firestore.collection('users').get();
      for (var doc in allUsersSnapshot.docs) {
        final referredUsers = (doc['referredUsers'] as List<dynamic>?) ?? [];
        if (referredUsers.any((user) => user['uid'] == uid)) {
          final updatedReferredUsers = referredUsers.map((user) {
            if (user['uid'] == uid) {
              return {
                'uid': uid,
                'name': name.trim(),
                'profileImageUrl': imageUrl ?? user['profileImageUrl'],
              };
            }
            return user;
          }).toList();

          await _firestore.collection('users').doc(doc.id).update({
            'referredUsers': updatedReferredUsers,
          });
        }
      }

      // Update bank details in pending withdrawals
      final withdrawalSnapshot = await _firestore
          .collection('withdrawals')
          .where('userId', isEqualTo: uid)
          .where('status', isEqualTo: 'Pending')
          .get();

      for (var withdrawal in withdrawalSnapshot.docs) {
        await _firestore.collection('withdrawals').doc(withdrawal.id).update({
          'bankName': bankName.trim(),
          'accountHolderName': accountHolderName.trim(),
          'accountNumber': accountNumber.trim(),
        });
      }

      SnackBarUtils.showSuccess('Success', 'Profile updated successfully');
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'no-user':
          message = 'Please log in to update your profile.';
          break;
        default:
          message = e.message ?? 'Failed to update profile.';
      }
      SnackBarUtils.showError('Error', message);
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
    } on FirebaseException catch (e) {
      String message;
      switch (e.code) {
        case 'permission-denied':
          message = 'Permission denied. Please try again.';
          break;
        default:
          message = 'Failed to update profile. Please try again.';
      }
      SnackBarUtils.showError('Error', message);
      debugPrint('FirebaseException: ${e.code} - ${e.message}');
    } catch (e) {
      SnackBarUtils.showError('Error', e.toString().replaceAll('Exception: ', ''));
      debugPrint('Exception: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Get Referred Users
  Future<List<Map<String, dynamic>>> getReferredUsers() async {
    try {
      final uid = auth.currentUser?.uid;
      if (uid == null) {
        SnackBarUtils.showError('Error', 'Please log in to view referred users.');
        return [];
      }

      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final referredUsers = data['referredUsers'] as List<dynamic>? ?? [];
        return referredUsers.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      SnackBarUtils.showError('Error', 'Failed to fetch referred users.');
      debugPrint('Exception: $e');
      return [];
    }
  }

  /// Get Current User Info
  Future<UserModel?> getUserInfo() async {
    try {
      final uid = auth.currentUser?.uid;
      if (uid == null) {
        SnackBarUtils.showError('Error', 'Please log in to view user info.');
        return null;
      }

      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      SnackBarUtils.showError('Error', 'Failed to fetch user info.');
      debugPrint('Exception: $e');
      return null;
    }
  }

  /// Logout User
  Future<void> signOut() async {
    try {
      await auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', false);
      await prefs.remove('uid');

      Get.offAll(() => Splashscreen());
      SnackBarUtils.showSuccess('Logged Out', 'You have been logged out.');
    } catch (e) {
      SnackBarUtils.showError('Error', 'Failed to log out.');
      debugPrint('Exception: $e');
    }
  }

  /// Delete Account
  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      final uid = auth.currentUser?.uid;
      if (uid == null) {
        throw 'User not logged in.';
      }

      // Step 1: Delete profile image from Firebase Storage (if exists)
      try {
        final ref = _storage.ref().child('profile_images/$uid.jpg');
        await ref.delete();
      } catch (e) {
        debugPrint('No profile image found or failed to delete: $e');
      }

      // Step 2: Delete user's earnings documents
      final earningsSnapshot = await _firestore
          .collection('earnings')
          .where('userId', isEqualTo: uid)
          .get();
      for (var doc in earningsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Step 3: Delete user's withdrawal documents
      final withdrawalsSnapshot = await _firestore
          .collection('withdrawals')
          .where('userId', isEqualTo: uid)
          .get();
      for (var doc in withdrawalsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Step 4: Remove user from referredUsers arrays in other users' documents
      final allUsersSnapshot = await _firestore.collection('users').get();
      for (var doc in allUsersSnapshot.docs) {
        final referredUsers = (doc['referredUsers'] as List<dynamic>?) ?? [];
        if (referredUsers.any((user) => user['uid'] == uid)) {
          final updatedReferredUsers = referredUsers.where((user) => user['uid'] != uid).toList();
          await _firestore.collection('users').doc(doc.id).update({
            'referredUsers': updatedReferredUsers,
          });
        }
      }

      // Step 5: Delete user document from Firestore
      await _firestore.collection('users').doc(uid).delete();

      // Step 6: Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Step 7: Delete Firebase Auth user
      await auth.currentUser?.delete();

      // Step 8: Navigate to LoginScreen
      isLoading.value = false;
      Get.offAll(() => const Splashscreen());
      SnackBarUtils.showSuccess('Success', 'Your account has been deleted permanently.');
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      String message;
      switch (e.code) {
        case 'requires-recent-login':
          message = 'Please log out and log in again to delete your account.';
          break;
        default:
          message = e.message ?? 'Failed to delete account.';
      }
      SnackBarUtils.showError('Error', message);
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
    } catch (e) {
      isLoading.value = false;
      SnackBarUtils.showError('Error', e.toString().replaceAll('Exception: ', ''));
      debugPrint('Exception: $e');
    }
  }

  /// Post UID to SharedPreferences
  Future<void> postDataToSP() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('uid', StaticData.uid);
  }
}

class StaticData {
  static String uid = '';
}