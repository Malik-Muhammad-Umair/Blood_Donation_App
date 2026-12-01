import 'package:BloodDonation/practice.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'home.dart';

class CompleteProfile extends StatefulWidget {
  @override
  State<CompleteProfile> createState() => CompleteProfileState();
}

class CompleteProfileState extends State<CompleteProfile> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Complete Profile"),
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Complete Profile",
              style: TextStyle(
                color: Color(0xFF263238),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFC62828),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Home(),
                    ));
              },
              child: Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}