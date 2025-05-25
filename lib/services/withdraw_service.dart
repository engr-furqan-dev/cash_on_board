import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';


import '../models/withdraw_model.dart';

class WithdrawalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> requestWithdrawal({
    required String userId,
    required double amount,
    required String currency,
    required String bankName,
    required String accountHolderName,
    required String accountNumber,
  }) async {
    try {
      String id = Uuid().v4();
      WithdrawalModel withdrawal = WithdrawalModel(
        id: id,
        userId: userId,
        amount: amount,
        currency: currency,
        bankName: bankName,
        accountHolderName: accountHolderName,
        accountNumber: accountNumber,
        status: 'pending',
        createdAt: Timestamp.now(),
      );
      await _firestore
          .collection('withdrawals')
          .doc(id)
          .set(withdrawal.toMap());
    } catch (e) {
      throw Exception('Withdrawal request failed: $e');
    }
  }

  Future<List<WithdrawalModel>> getUserWithdrawals(String userId) async {
    try {
      QuerySnapshot query = await _firestore
          .collection('withdrawals')
          .where('userId', isEqualTo: userId)
          // .orderBy('createdAt', descending: true)
          .get();
      return query.docs
          .map((doc) =>
          WithdrawalModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch withdrawals: $e');
    }
  }
}