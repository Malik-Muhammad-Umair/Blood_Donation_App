
import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

import 'auth/auth_service.dart';
import 'edit_profile.dart';
import 'history.dart';
import 'search_donor.dart';
import 'request_blood.dart';
// import 'profile_screen.dart';
import 'login_screen.dart';
// import '../service/auth_service.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => Navigation_State();
}

class Navigation_State extends State<Home> {

  int currentindex = 0;

  final List<Map<String, dynamic>> urgentRequests = [
    {
      'hospital': 'PIMS Hospital',
      'bloodGroup': 'B+',
      'units': '2 Units',
      'distance': '2.1 km',
      'status': 'Urgent',
    },
    {
      'hospital': 'Holy Family Hospital',
      'bloodGroup': 'O+',
      'units': '2 Units',
      'distance': '4.5 km',
      'status': 'Urgent',
    },
    {
      'hospital': 'Benazir Bhutto Hospital',
      'bloodGroup': 'A+',
      'units': '1 Unit',
      'distance': '3.2 km',
      'status': 'Urgent',
    },
    {
      'hospital': 'DHQ Hospital Rawalpindi',
      'bloodGroup': 'AB+',
      'units': '3 Units',
      'distance': '5.1 km',
      'status': 'Urgent',
    },
    {
      'hospital': 'Maryam Memorial Hospital',
      'bloodGroup': 'O-',
      'units': '2 Units',
      'distance': '6.2 km',
      'status': 'Urgent',
    },
    {
      'hospital': 'AFIC Hospital',
      'bloodGroup': 'B-',
      'units': '1 Unit',
      'distance': '7.0 km',
      'status': 'Urgent',
    },
  ];

  // Drawer
  Widget buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [

          SizedBox(height: 60),

          ListTile(
            leading: Icon(
              Icons.home,
              color: Colors.red,
            ),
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
            leading: Icon(
              Icons.person,
              color: Colors.red,
            ),
            title: Text(
              "Profile",
              style: TextStyle(
                color: Color(0xFFC62828),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: Icon(
              Icons.settings,
              color: Colors.red,
            ),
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
            leading: Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: Text(
              "Logout",
              style: TextStyle(
                color: Color(0xFFC62828),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () async {
              await AuthService().signOut();

              if (!mounted) return;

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
    );
  }

  // Promotional Banner
  Widget buildBanner() {
    return Container(
      height: 155,
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Color(0xFF171717),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Donate Blood,\nSave Lives',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Your small contribution can save someone\'s life.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.volunteer_activism,
            color: Colors.white,
            size: 85,
          ),
        ],
      ),
    );
  }

  // Search Donor
  Widget buildSearchBar() {
    return InkWell(
      onTap: () {
        setState(() {
          currentindex = 2;
        });
      },
      child: Container(
        height: 48,
        padding: EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: Colors.grey),
            SizedBox(width: 12),
            Text(
              'Find blood donor',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),
            Spacer(),
            Icon(
              Icons.tune,
              color: Color(0xFFC62828),
            ),
          ],
        ),
      ),
    );
  }

  // Blood Collection Tube Icon
  Widget bloodTubeIcon() {
    return SizedBox(
      height: 75,
      width: 70,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 7,
              width: 24,
              decoration: BoxDecoration(
                color: Color(0xFFC62828),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Container(
              height: 49,
              width: 20,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Color(0xFFC62828),
                  width: 2,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(10),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: 24,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Color(0xFFC62828),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Urgent Request Card
  Widget buildRequestCard(Map<String, dynamic> request) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 75,
                width: 70,
                decoration: BoxDecoration(
                  color: Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: bloodTubeIcon(),
              ),

              SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${request['bloodGroup']} (${request['units']})',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    SizedBox(height: 7),

                    Text(
                      request['hospital'],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    SizedBox(height: 7),

                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Colors.orange,
                          size: 16,
                        ),
                        Text(
                          request['distance'],
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () {},
                icon: Icon(Icons.more_vert),
              ),
            ],
          ),

          Divider(),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {},
                child: Text(
                  'Share',
                  style: TextStyle(
                    color: Colors.black87,
                  ),
                ),
              ),

              Text(
                request['status'],
                style: TextStyle(
                  color: Color(0xFFC62828),
                  fontWeight: FontWeight.bold,
                ),
              ),

              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Request accepted successfully',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFC62828),
                  foregroundColor: Colors.white,
                ),
                child: Text('Accept'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Home Screen
  Widget buildHome() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              'Hello, Ali',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            SizedBox(height: 5),

            Text(
              'Blood group: O+',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            SizedBox(height: 20),

            buildSearchBar(),

            SizedBox(height: 20),

            buildBanner(),

            SizedBox(height: 25),

            Text(
              'Urgent Requests Near You',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 15),

            ListView.builder(
              itemCount: urgentRequests.length,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return buildRequestCard(
                  urgentRequests[index],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // AppBar
      appBar: AppBar(
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
        title: Text(
          'Blood Donation',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications_none),
          ),
        ],
      ),

      // Drawer
      drawer: buildDrawer(),

      // Body Navigation
      body: currentindex == 0
          ? buildHome()
          : currentindex == 1
          ? RequestBlood()
          : currentindex == 2
          ? SearchDonor()
          : MyHistory(),

      // Curved Bottom Navigation
      bottomNavigationBar: CurvedNavigationBar(
        index: currentindex,
        height: 60,
        color: Color(0xFFC62828),
        buttonBackgroundColor: Color(0xFFF44336),
        backgroundColor: Colors.white,
        animationDuration: Duration(milliseconds: 300),

        items: [
          Icon(
            Icons.volunteer_activism,
            color: Colors.white,
            size: 26,
          ),
          Icon(
            Icons.add_circle_outline,
            color: Colors.white,
            size: 29,
          ),
          Icon(
            Icons.search,
            color: Colors.white,
            size: 27,
          ),
          Icon(
            Icons.history,
            color: Colors.white,
            size: 27,
          ),
        ],

        onTap: (index) {
          setState(() {
            currentindex = index;
          });
        },
      ),
    );
  }
}
