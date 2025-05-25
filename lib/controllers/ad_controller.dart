import 'package:cash_on_board/models/earning_model.dart';
import 'package:cash_on_board/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../utils/snackbar_utils.dart';

class AdController extends GetxController {
  static AdController get instance => Get.find();
  RewardedAd? _rewardedAd;
  var adLoading = false.obs;
  var adLoadError = ''.obs;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    _loadRewardedAd();
  }

  void _loadRewardedAd() {
    adLoading.value = true;
    adLoadError.value = '';
    RewardedAd.load(
      adUnitId: 'ca-app-pub-7779583976564996/6082171500', 
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad; 
          adLoading.value = false;
          adLoadError.value = '';
          print('Rewarded ad loaded successfully');
        },
        onAdFailedToLoad: (LoadAdError error) {
          _rewardedAd = null;
          adLoading.value = false;
          adLoadError.value = error.message;
          // SnackBarUtils.showError('Error', 'Failed to load ad.');
          print('Ad failed to load: $error');
        },
      ),
    );
  }

  Future<void> showRewardedAd(UserModel user) async {
    if (_rewardedAd == null) {
      print('Ad not loaded, attempting to reload...');
      _loadRewardedAd();
      SnackBarUtils.showSuccess('Please wait,',' ad is loading...');
      return;
    }

    try {
      await _rewardedAd!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) async {
          final today = DateTime.now().toIso8601String().split('T')[0];
          final adHistory = user.adHistory ?? {};
          adHistory[today] = (adHistory[today] ?? 0) + 1;

          await _firestore.collection('users').doc(user.uid).update({
            'balance': FieldValue.increment(2.0),
            'adHistory': adHistory,
          });
          await _firestore.collection('earnings').add({
            'userId': user.uid,
            'amount': 2.0,
            'type': 'ad',
            'currency': user.currency,
            'createdAt': Timestamp.now(),
          });
          SnackBarUtils.showSuccess('Reward Earned', 'You earned 2 ${user.currency}!');
        },
      );

      _rewardedAd = null;
      _loadRewardedAd(); // Preload the next ad
    } catch (e) {
      adLoadError.value = e.toString().replaceAll('Exception: ', '');
      // SnackBarUtils.showError('Error', 'Failed to show ad.');
      debugPrint('Exception: $e');
    }
  }

  // Fetch earning statistics for ads, signup, referral, and check-in
  Future<Map<String, Map<String, double>>> getEarningStats(String userId) async {
    try {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));
      final monthStart = DateTime(now.year, now.month, 1);
      final yearStart = DateTime(now.year, 1, 1);

      final earningsSnapshot = await _firestore
          .collection('earnings')
          .where('userId', isEqualTo: userId)
          .get();

      Map<String, Map<String, double>> stats = {
        'daily': {'ad': 0.0, 'signup': 0.0, 'referral': 0.0, 'check_in': 0.0},
        'weekly': {'ad': 0.0, 'signup': 0.0, 'referral': 0.0, 'check_in': 0.0},
        'monthly': {'ad': 0.0, 'signup': 0.0, 'referral': 0.0, 'check_in': 0.0},
        'yearly': {'ad': 0.0, 'signup': 0.0, 'referral': 0.0, 'check_in': 0.0},
      };

      for (var doc in earningsSnapshot.docs) {
        final earning = EarningModel.fromMap(doc.data(), doc.id);
        final createdAt = earning.createdAt.toDate();
        final amount = earning.amount;

        // Categorize by type and period
        void updateStats(String period, DateTime periodStart) {
          if (createdAt.isAfter(periodStart)) {
            stats[period]![earning.type] = stats[period]![earning.type]! + amount;
          }
        }

        updateStats('daily', todayStart);
        updateStats('weekly', weekStart);
        updateStats('monthly', monthStart);
        updateStats('yearly', yearStart);
      }

      return stats;
    } catch (e) {
      SnackBarUtils.showError('Error', 'Failed to fetch earning stats.');
      debugPrint('Exception: $e');
      return {};
    }
  }

  @override
  void onClose() {
    _rewardedAd?.dispose();
    super.onClose();
  }
}