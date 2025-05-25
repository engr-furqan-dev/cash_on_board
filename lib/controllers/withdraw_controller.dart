import 'package:cash_on_board/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/snackbar_utils.dart';

class WithdrawController extends GetxController {
  static WithdrawController get instance => Get.find();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var withdrawAmount = 0.0.obs;
  var bankDetailsAdded = false.obs;

  // Validate and submit withdrawal request
  Future<void> submitWithdrawalRequest(UserModel user, double amount) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      // Validate amount
      if (amount <= 0) {
        throw 'Amount must be greater than 0.';
      }
      if (amount < 500) {
        throw 'Minimum withdrawal amount is 500 ${user.currency}.';
      }
      if (amount > user.balance) {
        throw 'Insufficient balance.';
      }

      // Check if today is the 1st or 15th of the month
      final now = DateTime.now();
      if (now.day != 1 && now.day != 15) {
        throw 'Withdrawal requests are only allowed on the 1st and 15th of each month.';
      }

      // Check for pending withdrawal requests to prevent duplication
      final pendingRequests = await _firestore
          .collection('withdrawals')
          .where('userId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'Pending')
          .get();
      if (pendingRequests.docs.isNotEmpty) {
        throw 'You already have a pending withdrawal request.';
      }

      // Check withdrawal limit for the current month (max 2 requests)
      final currentMonthStart = DateTime(now.year, now.month, 1);
      final nextMonthStart = DateTime(now.year, now.month + 1, 1);
      final monthlyRequests = await _firestore
          .collection('withdrawals')
          .where('userId', isEqualTo: user.uid)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(currentMonthStart))
          .where('createdAt', isLessThan: Timestamp.fromDate(nextMonthStart))
          .get();
      if (monthlyRequests.docs.length >= 2) {
        throw 'You have reached the maximum of 2 withdrawal requests for this month.';
      }

      // Check if bank details exist
      if (user.bankName == null || user.accountholderName == null || user.accountNumber == null) {
        throw 'Bank details are required for withdrawal.';
      }

      // Submit withdrawal request
      await _firestore.collection('withdrawals').add({
        'userId': user.uid,
        'amount': amount,
        'currency': user.currency,
        'bankName': user.bankName,
        'accountHolderName': user.accountholderName,
        'accountNumber': user.accountNumber,
        'status': 'Pending',
        'createdAt': Timestamp.now(),
      });

      SnackBarUtils.showSuccess('Success', 'Withdrawal request submitted successfully.');
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      SnackBarUtils.showError('Error', errorMessage.value);
      debugPrint('Exception: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Add bank details
  Future<void> addBankDetails(UserModel user, String bankName, String accountHolderName, String accountNumber) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      // Validate bank details
      if (bankName.isEmpty || accountHolderName.isEmpty || accountNumber.isEmpty) {
        throw 'All bank details are required.';
      }
      if (!RegExp(r'^[0-9]+$').hasMatch(accountNumber)) {
        throw 'Account number must contain only digits.';
      }

      // Update user with bank details
      await _firestore.collection('users').doc(user.uid).update({
        'bankName': bankName,
        'accountHolderName': accountHolderName,
        'accountNumber': accountNumber,
      });

      bankDetailsAdded.value = true;
      SnackBarUtils.showSuccess('Success', 'Bank details added successfully.');
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      SnackBarUtils.showError('Error', errorMessage.value);
      debugPrint('Exception: $e');
    } finally {
      isLoading.value = false;
    }
  }
}