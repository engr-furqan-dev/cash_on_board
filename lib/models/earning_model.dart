import 'package:cloud_firestore/cloud_firestore.dart';

class EarningModel {
  final String id;
  final String userId;
  final double amount;
  final String type; // ad, referral, signup
  final String currency;
  final Timestamp createdAt;

  EarningModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    required this.currency,
    required this.createdAt,
  });

  factory EarningModel.fromMap(Map<String, dynamic> data, String id) {
    return EarningModel(
      id: id,
      userId: data['userId'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      type: data['type'] ?? '',
      currency: data['currency'] ?? 'INR',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amount': amount,
      'type': type,
      'currency': currency,
      'createdAt': createdAt,
    };
  }
}