import 'package:flutter/material.dart';
import 'package:test1/authentication/login_page.dart';
import 'package:test1/data/user_data.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children:[ SingleChildScrollView(
        padding:EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            _buildProfileHeader(),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Card(
                color: Colors.white,
                elevation: 6,
                shadowColor: Colors.black.withValues(alpha: 0.4),
                child: Padding(
                  padding: EdgeInsetsGeometry.all(10),
                  child: _buildUserInfoCard(),
                ),
              ),
            ),

          ],
        ),
      ),
        Positioned(
          left: 15,
          right: 15,
          bottom: 5,
          child: _buildLogOutButton(context),
        ),
    ]
    );


  }

  _buildProfileHeader() {
    return Container(
      clipBehavior: Clip.antiAlias,
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      padding: EdgeInsets.all(30),
      child: Column(
        children: [
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue, width: 5),
            ),
            child: ClipOval(
              child: Image.asset("assets/image/cat2.png", fit: BoxFit.cover),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${(UserData.username![0].toUpperCase() + UserData.username!.substring(1))}",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      Icon(Icons.email, color: Colors.grey),
                      SizedBox(width: 10),
                      Text(
                        "${UserData.email} ",
                        style: TextStyle(fontSize: 15, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _buildUserInfoCard() {
    return Column(
      children: [
        _buildInfoRow(
          "Username",
          Icons.person,
          "${(UserData.username![0].toUpperCase() + UserData.username!.substring(1))}",
        ),
        SizedBox(height: 15),
        _buildInfoRow("Email", Icons.email, "${UserData.email}"),
        SizedBox(height: 15),
        _buildInfoRow("Age", Icons.calendar_month, "${UserData.age}"),
        SizedBox(height: 15),
        _buildInfoRow("Gender", Icons.wc, "${UserData.selectedGender}"),
      ],
    );
  }

  _buildInfoRow(String label, IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 10.0, left: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 30),
          SizedBox(width: 15),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(fontSize: 17, color: Colors.grey),
            ),
          ),
          SizedBox(width: 50),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.start,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  _buildLogOutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadiusGeometry.circular(10),
        ),
        child: MaterialButton(
          height: 50,
          minWidth: double.infinity,
          onPressed: () {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout , color: Colors.white,),
              SizedBox(width: 10,),
              Text( "Log Out" ,style: TextStyle(fontSize: 17, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
