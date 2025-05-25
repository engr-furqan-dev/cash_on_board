// // File: lib/services/ad_service.dart
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
// import '../models/user_model.dart';


// class AdService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   Future<bool> canWatchAd(UserModel user) async {
//     String today = DateTime.now().toIso8601String().substring(0, 10);
//     int adCount = (user.adHistory[today] ?? 0) as int;
//     return adCount < 5;
//   }

//   Future<void> watchAd(UserModel user, Function onAdWatched) async {
//     String today = DateTime.now().toIso8601String().substring(0, 10);
//     int adCount = (user.adHistory[today] ?? 0) as int;

//     if (adCount >= 5) {
//       throw Exception('Daily ad limit reached');
//     }

//     RewardedAd? rewardedAd;
//     await RewardedAd.load(
//       adUnitId: 'ca-app-pub-3940256099942544/5224354917', // Replace with your AdMob ad unit ID
//       request: AdRequest(),
//       rewardedAdLoadCallback: RewardedAdLoadCallback(
//         onAdLoaded: (ad) {
//           rewardedAd = ad;
//           ad.show(onUserEarnedReward: (AdWithoutView ad, RewardItem reward) async {
//             try {
//               await _firestore.collection('users').doc(user.uid).update({
//                 'balance': FieldValue.increment(2.0),
//                 'adHistory.$today': FieldValue.increment(1),
//               });
//               await _firestore.collection('earnings').add({
//                 'userId': user.uid,
//                 'amount': 2.0,
//                 'type': 'ad',
//                 'currency': user.currency,
//                 'createdAt': Timestamp.now(),
//               });
//               onAdWatched();
//             } catch (e) {
//               throw Exception('Failed to record ad reward: $e');
//             }
//           });
//         },
//         onAdFailedToLoad: (LoadAdError error) {
//           throw Exception('Ad failed to load: $error');
//         },
//       ),
//     );
//   }
// }
