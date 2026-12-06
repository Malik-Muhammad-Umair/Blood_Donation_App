
import 'package:flutter/material.dart';
import 'home.dart';

class MyHistory extends StatefulWidget {
  @override
  State<MyHistory> createState() => MyHistoryState();
}

class MyHistoryState extends State<MyHistory> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My History"),
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "My History",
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
                  ),
                );
              },
              child: Text("My History"),
            ),
          ],
        ),
      ),
    );
  }
}
