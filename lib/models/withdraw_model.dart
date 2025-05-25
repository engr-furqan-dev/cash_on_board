import 'package:cloud_firestore/cloud_firestore.dart';

class WithdrawalModel {
  final String id;
  final String userId;
  final double amount;
  final String currency;
  final String bankName;
  final String accountHolderName;
  final String accountNumber;
  final String status; // pending, approved, rejected
  final Timestamp createdAt;

  WithdrawalModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.bankName,
    required this.accountHolderName,
    required this.accountNumber,
    required this.status,
    required this.createdAt,
  });

  factory WithdrawalModel.fromMap(Map<String, dynamic> data, String id) {
    return WithdrawalModel(
      id: id,
      userId: data['userId'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      currency: data['currency'] ?? 'INR',
      bankName: data['bankName'] ?? '',
      accountHolderName: data['accountHolderName'] ?? '',
      accountNumber: data['accountNumber'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amount': amount,
      'currency': currency,
      'bankName': bankName,
      'accountHolderName': accountHolderName,
      'accountNumber': accountNumber,
      'status': status,
      'createdAt': createdAt,
    };
  }
}