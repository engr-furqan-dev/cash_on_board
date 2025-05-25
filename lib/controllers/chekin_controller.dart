import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:cash_on_board/models/user_model.dart';
import 'package:cash_on_board/utils/snackbar_utils.dart';
import 'package:intl/intl.dart';

class DailyCheckInController extends GetxController {
  static DailyCheckInController get instance => Get.find();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  RxBool isCheckingIn = false.obs;

  final checkInRewards = [5.0, 10.0, 15.0, 20.0, 25.0, 30.0, 35.0];

  Future<void> performCheckIn(UserModel user) async {
    if (isCheckingIn.value) return;
    
    isCheckingIn.value = true;
    try {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final userRef = _firestore.collection('users').doc(user.uid);
      
      // Get current check-in data
      final userDoc = await userRef.get();
      final currentData = userDoc.data() ?? {};
      final lastCheckIn = currentData['lastCheckIn'] as String?;
      final checkInStreak = currentData['checkInStreak'] as int? ?? 0;

      // Check if already checked in today
      if (lastCheckIn == today) {
        SnackBarUtils.showSuccess('Already Checked In', 'You have already checked in today!');
        return;
      }

      // Calculate reward
      final rewardIndex = checkInStreak % checkInRewards.length;
      final reward = checkInRewards[rewardIndex];
      final newStreak = (lastCheckIn == DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(Duration(days: 1))))
          ? checkInStreak + 1
          : 1;

      // Update user data
      await userRef.update({
        'balance': FieldValue.increment(reward),
        'lastCheckIn': today,
        'checkInStreak': newStreak,
      });

      // Record earning
      await _firestore.collection('earnings').add({
        'userId': user.uid,
        'amount': reward,
        'type': 'check_in',
        'currency': user.currency,
        'createdAt': Timestamp.now(),
      });

      SnackBarUtils.showSuccess(
        'Check-In Successful',
        'You earned $reward ${user.currency} for day ${newStreak}!',
      );
    } catch (e) {
      SnackBarUtils.showError('Error', 'Failed to check in: $e');
    } finally {
      isCheckingIn.value = false;
    }
  }
}