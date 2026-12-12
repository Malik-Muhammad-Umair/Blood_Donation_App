import 'package:BloodDonation/home.dart';
// import 'package:BloodDonation/settings.dart';
import 'package:flutter/material.dart';
import 'package:BloodDonation/register_screen.dart';
import 'login_screen.dart';

class SelectionScreen extends StatelessWidget {
  const SelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Make Your Selection"),
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.water_drop,
              size: 90,
              color: Color(0xFFC62828),
            ),

            SizedBox(height: 15),

            Text(
              "Welcome Back!",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Color(0xFFC62828),
              ),
            ),

            SizedBox(height: 10),

            Text(
              "Donate Blood, Save Lives",
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF263238),
              ),
            ),

            SizedBox(height: 35),

            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFC62828),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RegisterScreen(),
                    ),
                  );
                },
                icon: Icon(Icons.person_add),
                label: Text("Regester"),
              ),
            ),

            SizedBox(height: 15),

            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF263238),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LoginScreen(),
                    ),
                  );
                },
                icon: Icon(Icons.login),
                label: Text("Login"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}