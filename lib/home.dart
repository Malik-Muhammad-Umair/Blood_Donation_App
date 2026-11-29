import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/cupertino.dart';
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
      Center(
        child: Text(
          "Home",
          style: TextStyle(fontSize: 24),
        ),
      ),
      Center(
        child: Text(
          "Search",
          style: TextStyle(fontSize: 24),
        ),
      ),
      Center(
        child: Text(
          "Request",
          style: TextStyle(fontSize: 24),
        ),
      ),
      Center(
        child: Text(
          "Profile",
          style: TextStyle(fontSize: 24),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome Back"),
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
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