// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:uuid/uuid.dart';
// import 'dart:io';
// import '../models/user_model.dart';
// import '../utils/currency_utils.dart';

// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseStorage _storage = FirebaseStorage.instance;

//   Future<UserModel?> signUp({
//     required String name,
//     required String email,
//     required String password,
//     required String country,
//     File? profileImage,
//     String? bankName,
//     String? accountHolderName,
//     String? accountNumber,
//     String? referralCode,
//   }) async {
//     try {
//       // Validate email existence
//       final emailQuery = await _firestore
//           .collection('users')
//           .where('email', isEqualTo: email)
//           .get();
//       if (emailQuery.docs.isNotEmpty) {
//         throw Exception('Email already exists');
//       }

//       // Validate referral code
//       if (referralCode != null && referralCode.isNotEmpty) {
//         final referralQuery = await _firestore
//             .collection('users')
//             .where('referralCode', isEqualTo: referralCode)
//             .get();
//         if (referralQuery.docs.isEmpty) {
//           throw Exception('Invalid referral code');
//         }
//       }

//       // Create user with Firebase Auth
//       UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       String uid = userCredential.user!.uid;
//       String currency = CurrencyUtils.getCurrencyForCountry(country);
//       double initialBalance = 100.0; // Signup bonus

//       // Handle referral code
//       String? userReferralCode;
//       if (referralCode != null && referralCode.isNotEmpty) {
//         final referralQuery = await _firestore
//             .collection('users')
//             .where('referralCode', isEqualTo: referralCode)
//             .get();
//         if (referralQuery.docs.isNotEmpty) {
//           initialBalance += 50.0; // Referral bonus
//           String referrerUid = referralQuery.docs.first.id;
//           await _firestore.collection('users').doc(referrerUid).update({
//             'balance': FieldValue.increment(10.0),
//             'referredUsers': FieldValue.arrayUnion([uid]),
//           });
//           await _firestore.collection('earnings').add({
//             'userId': referrerUid,
//             'amount': 10.0,
//             'type': 'referral',
//             'currency': currency,
//             'createdAt': Timestamp.now(),
//           });
//         }
//       }

//       // Generate unique referral code
//       userReferralCode = Uuid().v4().substring(0, 8).toUpperCase();
//       final referralCodeQuery = await _firestore
//           .collection('users')
//           .where('referralCode', isEqualTo: userReferralCode)
//           .get();
//       while (referralCodeQuery.docs.isNotEmpty) {
//         userReferralCode = Uuid().v4().substring(0, 8).toUpperCase();
//       }

//       // Upload profile image
//       String? profileImageUrl;
//       if (profileImage != null) {
//         final ref = _storage.ref().child('profile_images/$uid.jpg');
//         await ref.putFile(profileImage);
//         profileImageUrl = await ref.getDownloadURL();
//       }

//       // Create user document
//       UserModel user = UserModel(
//         uid: uid,
//         name: name,
//         email: email,
//         profileImageUrl: profileImageUrl,
//         bankName: bankName,
//         accountholderName: accountHolderName,
//         accountNumber: accountNumber,
//         country: country,
//         referralCode: userReferralCode,
//         balance: initialBalance,
//         currency: currency,
//         referredUsers: [],
//         adHistory: {},
//         createdAt: Timestamp.now(), password: password, cnfpassword: password,
//       );

//       await _firestore.collection('users').doc(uid).set(user.toMap());

//       // Record signup earning
//       await _firestore.collection('earnings').add({
//         'userId': uid,
//         'amount': 100.0,
//         'type': 'signup',
//         'currency': currency,
//         'createdAt': Timestamp.now(),
//       });

//       if (referralCode != null && referralCode.isNotEmpty) {
//         await _firestore.collection('earnings').add({
//           'userId': uid,
//           'amount': 50.0,
//           'type': 'referral',
//           'currency': currency,
//           'createdAt': Timestamp.now(),
//         });
//       }

//       return user;
//     } on FirebaseAuthException catch (e) {
//       throw Exception(e.message ?? 'Authentication failed');
//     } catch (e) {
//       throw Exception('Sign-up failed: $e');
//     }
//   }

//   Future<UserModel?> login(String email, String password) async {
//     try {
//       UserCredential userCredential = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//       DocumentSnapshot doc = await _firestore
//           .collection('users')
//           .doc(userCredential.user!.uid)
//           .get();
//       if (doc.exists) {
//         return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
//       }
//       return null;
//     } on FirebaseAuthException catch (e) {
//       throw Exception(e.message ?? 'Login failed');
//     } catch (e) {
//       throw Exception('Login failed: $e');
//     }
//   }

//   Future<void> logout() async {
//     try {
//       await _auth.signOut();
//     } catch (e) {
//       throw Exception('Logout failed: $e');
//     }
//   }

//   Future<UserModel?> getCurrentUser() async {
//     try {
//       User? user = _auth.currentUser;
//       if (user != null) {
//         DocumentSnapshot doc =
//             await _firestore.collection('users').doc(user.uid).get();
//         if (doc.exists) {
//           return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
//         }
//       }
//       return null;
//     } catch (e) {
//       throw Exception('Error fetching user: $e');
//     }
//   }

//   Future<void> updateUserProfile({
//     required String uid,
//     String? name,
//     File? profileImage,
//     String? bankName,
//     String? accountHolderName,
//     String? accountNumber,
//   }) async {
//     try {
//       Map<String, dynamic> updates = {};
//       if (name != null) updates['name'] = name;
//       if (bankName != null) updates['bankName'] = bankName;
//       if (accountHolderName != null) updates['accountHolderName'] = accountHolderName;
//       if (accountNumber != null) updates['accountNumber'] = accountNumber;
//       if (profileImage != null) {
//         final ref = _storage.ref().child('profile_images/$uid.jpg');
//         await ref.putFile(profileImage);
//         updates['profileImageUrl'] = await ref.getDownloadURL();
//       }
//       await _firestore.collection('users').doc(uid).update(updates);
//     } catch (e) {
//       throw Exception('Profile update failed: $e');
//     }
//   }

//   Future<void> deleteAccount(String uid) async {
//     try {
//       await _firestore.collection('users').doc(uid).delete();
//       await _auth.currentUser!.delete();
//     } catch (e) {
//       throw Exception('Account deletion failed: $e');
//     }
//   }
// }