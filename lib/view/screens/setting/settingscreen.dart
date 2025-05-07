import 'package:cash_on_board/utils/color_utils.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final String name = "Ali Ahmad";
  final String email = "ali@example.com";

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: Text('Settings')),
        body: ListView(
          children: [
            SizedBox(height: height*0.03),
            CircleAvatar(
              radius: 50,

            ),
            SizedBox(height: height*0.02),
            Center(child: Text(name, style: TextStyle(fontSize: width*0.055, fontWeight: FontWeight.bold,color: ColorUtils.darkgrey,))),
            Center(child: Text(email)),
            Divider(height: 40),
            ListTile(
              leading: Icon(Icons.edit),
              title: Text("Edit Profile"),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.privacy_tip),
              title: Text("Privacy Policy"),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.info_outline),
              title: Text("About Us"),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.delete_forever),
              title: Text("Delete Account"),
              onTap: () {},
            ),

          ],
        ),
      ),
    );
  }
}
