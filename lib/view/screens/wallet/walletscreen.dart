import 'package:flutter/material.dart';

import '../../../utils/color_utils.dart';

class WalletScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: Text('Wallet')),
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
                    subtitle: Text('₹50', style: TextStyle(fontSize: width*0.075, fontWeight: FontWeight.bold)),
                  ),
                ),
                SizedBox(height: height*0.03),
                ElevatedButton.icon(
                  icon: Icon(Icons.money,size:width*0.06,color: ColorUtils.darkgrey,),
                  label: Text("Withdraw Money",style: TextStyle(fontSize: width*0.045,color: ColorUtils.darkgrey),),
                  onPressed: () {
                    // show rewarded ad logic here
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                    textStyle: TextStyle(fontSize: 16),
                    backgroundColor: Colors.green,
                  ),
                ),
                SizedBox(height: height*0.03),
                Text('Transaction History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Expanded(
                  child: ListView(
                    children: [
                      ListTile(title: Text("Withdraw to Bank"), trailing: Text("- ₹20")),
                      ListTile(title: Text("Watched Ad"), trailing: Text("+ ₹1")),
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
