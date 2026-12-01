
import 'package:BloodDonation/login_screen.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

class Home extends StatefulWidget {
  @override
  State<Home> createState() => Navigation_State();
}

class Navigation_State extends State<Home> {
  int currentindex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      GridView.count(
        crossAxisCount: 2,
        padding: EdgeInsets.all(10),
        children: [
          Container(
            margin: EdgeInsets.all(8),
            color: Colors.red,
            child: Center(child: Text("Donate Blood")),
          ),

          Container(
            margin: EdgeInsets.all(8),
            color: Colors.red,
            child: Center(child: Text("Find Donor")),
          ),

          Container(
            margin: EdgeInsets.all(8),
            color: Colors.red,
            child: Center(child: Text("Blood Requests")),
          ),

          Container(
            margin: EdgeInsets.all(8),
            color: Colors.red,
            child: Center(child: Text("My Profile")),
          ),
        ],
      ),

      Center(
        child: Text("Search", style: TextStyle(fontSize: 24)),
      ),

      Center(
        child: Text("Request", style: TextStyle(fontSize: 24)),
      ),

      Center(
        child: Text("Profile", style: TextStyle(fontSize: 24)),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome Back"),
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
      ),

      drawer: Drawer(
        child: ListView(
          children: [
            SizedBox(height: 60),

            ListTile(
              leading: Icon(Icons.home, color: Colors.red),
              title: Text(
                "Home",
                style: TextStyle(
                  color: Color(0xFFC62828),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                setState(() {
                  currentindex = 0;
                });
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: Icon(Icons.person, color: Colors.red),
              title: Text(
                "Profile",
                style: TextStyle(
                  color: Color(0xFFC62828),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                setState(() {
                  currentindex = 3;
                });
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: Icon(Icons.settings, color: Colors.red),
              title: Text(
                "Setting",
                style: TextStyle(
                  color: Color(0xFFC62828),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            Divider(),

            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text(
                "Logout",
                style: TextStyle(
                  color: Color(0xFFC62828),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(),
                  ),
                      (route) => false,
                );
              },
            ),
          ],
        ),
      ),

      body: screens[currentindex],

      bottomNavigationBar: CurvedNavigationBar(
        index: currentindex,
        backgroundColor: Color(0xFFF8F9FA),
        color: Color(0xFFC62828),
        buttonBackgroundColor: Color(0xFFEF5350),
        height: 70,

        onTap: (index) {
          setState(() {
            currentindex = index;
          });
        },

        items: [
          Icon(Icons.home, color: Colors.white),
          Icon(Icons.search, color: Colors.white),
          Icon(Icons.add_circle_outline, color: Colors.white),
          Icon(Icons.person, color: Colors.white),
        ],
      ),
    );
  }
}
