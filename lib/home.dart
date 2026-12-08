
import 'package:BloodDonation/login_screen.dart';
import 'package:BloodDonation/request_blood.dart';
import 'package:BloodDonation/search_donor.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

import 'blood_stock.dart';
import 'edit_profile.dart';
import 'history.dart';

class Home extends StatefulWidget {
  @override
  State<Home> createState() => Navigation_State();
}

class Navigation_State extends State<Home> {
  int currentindex = 0;
  bool isAvailable = true;
  bool isGrid = true;

  final List<Map<String, dynamic>> urgentRequests = [
    {
      "hospital": "PIMS Hospital",
      "distance": "2.1 km",
      "bloodGroup": "B+",
      "units": "2 Units",
      "status": "Urgent",
    },
    {
      "hospital": "Holy Family Hospital",
      "distance": "4.5 km",
      "bloodGroup": "O+",
      "units": "2 Units",
      "status": "Urgent",
    },
    {
      "hospital": "Benazir Bhutto Hospital",
      "distance": "3.2 km",
      "bloodGroup": "A+",
      "units": "1 Unit",
      "status": "Urgent",
    },
    {
      "hospital": "DHQ Hospital Rawalpindi",
      "distance": "5.0 km",
      "bloodGroup": "AB+",
      "units": "3 Units",
      "status": "Urgent",
    },
    {
      "hospital": "Maryam Memorial Hospital",
      "distance": "6.2 km",
      "bloodGroup": "O-",
      "units": "1 Unit",
      "status": "Urgent",
    },
    {
      "hospital": "AFIC Hospital",
      "distance": "7.1 km",
      "bloodGroup": "A-",
      "units": "2 Units",
      "status": "Urgent",
    },
  ];

  Widget buildHomePage() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, Ali",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  "Blood group: O+",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),

                SizedBox(height: 15),

                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "I am available to donate",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),

                            SizedBox(height: 3),

                            Text(
                              "Next eligible: Today",
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Switch(
                        value: isAvailable,
                        activeThumbColor: Colors.green,
                        onChanged: (value) {
                          setState(() {
                            isAvailable = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          isGrid
              ? GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(10),
            crossAxisSpacing: 5,
            mainAxisSpacing: 5,
            childAspectRatio: 2.2,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SearchDonor(),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color(0xFFFFCACA)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search, color: Color(0xFFF44336)),
                      SizedBox(width: 8),
                      Text("Find Donor"),
                    ],
                  ),
                ),
              ),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RequestBlood(),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color(0xFFFFCACA)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.volunteer_activism,
                        color: Color(0xFFF44336),
                      ),
                      SizedBox(width: 8),
                      Text("Request Blood"),
                    ],
                  ),
                ),
              ),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MyHistory(),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color(0xFFFFCACA)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, color: Color(0xFFF44336)),
                      SizedBox(width: 8),
                      Text("My History"),
                    ],
                  ),
                ),
              ),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BloodStock(),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color(0xFFFFCACA)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bloodtype, color: Color(0xFFF44336)),
                      SizedBox(width: 8),
                      Text("Blood Stock"),
                    ],
                  ),
                ),
              ),
            ],
          )
              : ListView(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(10),
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red.shade200),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  leading: Icon(Icons.search, color: Colors.red),
                  title: Text("Find Donor"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SearchDonor(),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 5),

              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red.shade200),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.volunteer_activism,
                    color: Colors.red,
                  ),
                  title: Text("Request Blood"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RequestBlood(),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 5),

              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red.shade200),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  leading: Icon(Icons.history, color: Colors.red),
                  title: Text("My History"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MyHistory(),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 5),

              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red.shade200),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  leading: Icon(Icons.bloodtype, color: Colors.red),
                  title: Text("Blood Stock"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BloodStock(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              children: [
                Text(
                  "Urgent Request Near you",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 10),

                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: urgentRequests.length,
                  itemBuilder: (context, index) {
                    final request = urgentRequests[index];

                    return Card(
                      margin: EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Color(0xFFF44336),
                              child: Text(
                                request["bloodGroup"],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            SizedBox(width: 10),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${request["hospital"]} · ${request["distance"]}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),

                                  SizedBox(height: 4),

                                  Text(
                                    "${request["units"]} - ${request["status"]}",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            ElevatedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Request Accepted"),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFF44336),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                minimumSize: Size(0, 30),
                              ),
                              child: Text(
                                "Accept",
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      buildHomePage(),
      SearchDonor(),
      RequestBlood(),
      ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          currentindex == 0
              ? "Blood Donation"
              : currentindex == 1
              ? "Find Donor"
              : currentindex == 2
              ? "Request Blood"
              : "Profile",
        ),

        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,

        actions: [
          if (currentindex == 0)
            IconButton(
              onPressed: () {
                setState(() {
                  isGrid = !isGrid;
                });
              },
              icon: Icon(
                isGrid
                    ? Icons.view_agenda_outlined
                    : Icons.grid_view_rounded,
              ),
            ),

          IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications),
          ),
        ],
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
