import 'package:flutter/material.dart';

import '../../../utils/color_utils.dart';

class ReferralsScreen extends StatelessWidget {

  final String referCode = "XYZ123";

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: Text('Refer & Earn')),
        body: Container(
          height: height,
          width: width,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text("Invite your friends and earn ₹5 on each signup!", style: TextStyle(
                  color: ColorUtils.darkgrey,
                  fontSize: width * 0.04,
                  fontWeight: FontWeight.w500,
                ),),
                SizedBox(height: height*0.03),
                Card(
                  color: Colors.deepPurple[50],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text("Your Refer Code",style: TextStyle(
                      color: ColorUtils.darkgrey,
                      fontSize: width * 0.04,
                      fontWeight: FontWeight.w500,
                    ),),
                    subtitle: Text(referCode, style: TextStyle(fontSize: width*0.055, fontWeight: FontWeight.bold)),
                    trailing: IconButton(
                      icon: Icon(Icons.copy),
                      onPressed: () {
                        // Copy code logic
                      },
                    ),
                  ),
                ),
                SizedBox(height: height*0.05),
                ElevatedButton.icon(
                  icon: Icon(Icons.share),
                  label: Text("Share Code"),
                  onPressed: () {
                    // Share logic
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
