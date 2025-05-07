import 'package:cash_on_board/utils/color_utils.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;


    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: Text('Welcome Back!')),
        body: Container(
          height: height,
          width: width,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text('Your Balance', style: TextStyle(fontSize: width*0.045)),
                    subtitle: Text('₹12', style: TextStyle(fontSize: width*0.075, fontWeight: FontWeight.bold)),
                    trailing: Icon(Icons.account_balance_wallet, size: width*0.1),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: Icon(Icons.play_circle_fill,size:width*0.06,color: ColorUtils.darkgrey,),
                  label: Text("Tap to Watch Ad & Earn ₹1",style: TextStyle(fontSize: width*0.045,color: ColorUtils.darkgrey),),
                  onPressed: () {
                    // show rewarded ad logic here
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                    textStyle: TextStyle(fontSize: 16),
                    backgroundColor: Colors.green,
                  ),
                ),
                SizedBox(height: width*0.06),
                LinearProgressIndicator(
                  value: 0.6, // suppose 3 out of 5 ads watched
                  backgroundColor: ColorUtils.lightGrey,
                  valueColor: AlwaysStoppedAnimation<Color>(ColorUtils.primaryBlue),
                ),
                SizedBox(height: width*0.03),
                Text('3 out of 5 ads watched today',style: TextStyle(fontSize: width*0.04,color: ColorUtils.darkgrey),),
                SizedBox(height: width*0.06),
                Text('Recent Earnings', style: TextStyle(fontSize: width*0.05, fontWeight: FontWeight.bold,color: ColorUtils.darkgrey)),
                Expanded(
                  child: ListView(
                    children: [
                      ListTile(title: Text("Watched Ad"), trailing: Text("+ ₹1")),
                      ListTile(title: Text("Referral Bonus"), trailing: Text("+ ₹5")),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
