import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
 final String phoneNumber;
  final String? profileImageUrl;
  final String bankName;
  final String accountholderName;
  final String accountNumber;
  final String country;
  final String referralCode;
  final double balance;
  final String currency;
  final List<dynamic> referredUsers;
  final Map<String, dynamic>? adHistory;
  final Timestamp createdAt;
  final String? lastCheckIn;
  final int? checkInStreak;

  UserModel({
    required this.uid,
    required this.name,
    required this.phoneNumber,
    this.profileImageUrl,
    required this.bankName,
    required this.accountholderName,
    required this.accountNumber,
    required this.country,
    required this.referralCode,
    required this.balance,
    required this.currency,
    required this.referredUsers,
    this.adHistory,
    required this.createdAt,
    this.lastCheckIn,
    this.checkInStreak,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      bankName: map['bankName'] ?? '',
      accountholderName: map['accountholderName'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      country: map['country'] ?? '',
      referralCode: map['referralCode'] ?? '',
      balance: (map['balance'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? '',
      referredUsers: map['referredUsers'] ?? [],
      adHistory: map['adHistory'],
      createdAt: map['createdAt'] ?? Timestamp.now(),
      lastCheckIn: map['lastCheckIn'],
      checkInStreak: map['checkInStreak'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'bankName': bankName,
      'accountholderName': accountholderName,
      'accountNumber': accountNumber,
      'country': country,
      'referralCode': referralCode,
      'balance': balance,
      'currency': currency,
      'referredUsers': referredUsers,
      'adHistory': adHistory,
      'createdAt': createdAt,
      'lastCheckIn': lastCheckIn,
      'checkInStreak': checkInStreak,
    };
  }
}