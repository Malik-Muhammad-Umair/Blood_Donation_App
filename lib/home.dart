
import 'dart:math' as math;

import 'package:BloodDonation/service/complete_profile.dart';
import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_service.dart';
import 'edit_profile.dart';
import 'history.dart';
import 'search_donor.dart';
import 'request_blood.dart';
import 'login_screen.dart';

import 'model/complete_profile.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => Navigation_State();
}

class Navigation_State extends State<Home> {

  int currentindex = 0;

  final profileService = CompleteProfileService();

  final database = Supabase.instance.client;

  CompleteProfileModel? profile;

  bool isLoadingProfile = true;
  bool isLoadingRequests = true;

  List<Map<String, dynamic>> urgentRequests = [];

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // Fetch User Profile
  Future<void> loadProfile() async {

    final user = database.auth.currentUser;

    if (user == null) {
      setState(() {
        isLoadingProfile = false;
        isLoadingRequests = false;
      });
      return;
    }

    try {

      final result = await profileService.getProfile(user.id);

      if (!mounted) return;

      setState(() {
        profile = result;
        isLoadingProfile = false;
      });

      // Fetch Requests After Profile
      await loadPendingRequests();

    } catch (e) {

      if (!mounted) return;

      setState(() {
        isLoadingProfile = false;
      });

      debugPrint('Profile Fetch Error: $e');

    }
  }

  // Haversine Formula
  double calculateDistance(
      double lat1,
      double lon1,
      double lat2,
      double lon2,
      ) {

    const double earthRadius = 6371;

    double latitudeDifference = (lat2 - lat1) * math.pi / 180;
    double longitudeDifference = (lon2 - lon1) * math.pi / 180;

    double a =
        math.sin(latitudeDifference / 2) *
            math.sin(latitudeDifference / 2) +
            math.cos(lat1 * math.pi / 180) *
                math.cos(lat2 * math.pi / 180) *
                math.sin(longitudeDifference / 2) *
                math.sin(longitudeDifference / 2);

    double c = 2 * math.atan2(
      math.sqrt(a),
      math.sqrt(1 - a),
    );

    return earthRadius * c;
  }

  // Fetch All Pending Requests
  Future<void> loadPendingRequests() async {

    if (profile == null) {
      setState(() {
        isLoadingRequests = false;
      });
      return;
    }

    try {

      final response = await database
          .from('request_blood')
          .select()
          .eq('status', 'Pending');

      List<Map<String, dynamic>> requests =
      List<Map<String, dynamic>>.from(response);

      // Calculate Distance
      for (var request in requests) {

        double requestLatitude =
        (request['latitude'] as num).toDouble();

        double requestLongitude =
        (request['longitude'] as num).toDouble();

        double distance = calculateDistance(
          profile!.latitude,
          profile!.longitude,
          requestLatitude,
          requestLongitude,
        );

        request['distance'] = distance;
      }

      // Sort Nearest Requests First
      requests.sort((a, b) {
        return (a['distance'] as double)
            .compareTo(b['distance'] as double);
      });

      if (!mounted) return;

      setState(() {
        urgentRequests = requests;
        isLoadingRequests = false;
      });

    } catch (e) {

      debugPrint('Request Fetch Error: $e');

      if (!mounted) return;

      setState(() {
        isLoadingRequests = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load blood requests: $e'),
        ),
      );
    }
  }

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

  // Format Date
  String formatRequestDate(dynamic date) {

    if (date == null) return 'Not specified';

    try {
      DateTime parsedDate = DateTime.parse(date.toString());

      return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';

    } catch (e) {
      return date.toString();
    }
  }

  // Urgent Request Card
  Widget buildRequestCard(Map<String, dynamic> request) {

    double distance = request['distance'];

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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                      '${request['blood_group']} (${request['units']} Units)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    SizedBox(height: 7),

                    Text(
                      request['hospital'] ?? 'Hospital not specified',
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

                        SizedBox(width: 3),

                        Text(
                          '${distance.toStringAsFixed(1)} km away',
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

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  request['urgency'] ?? 'Normal',
                  style: TextStyle(
                    color: Color(0xFFC62828),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          Divider(height: 25),

          // Patient Name
          Row(
            children: [

              Icon(
                Icons.person,
                color: Colors.grey,
                size: 18,
              ),

              SizedBox(width: 8),

              Text(
                'Patient: ${request['patient_name'] ?? 'N/A'}',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),

          SizedBox(height: 10),

          // Location
          Row(
            children: [

              Icon(
                Icons.location_city,
                color: Colors.grey,
                size: 18,
              ),

              SizedBox(width: 8),

              Expanded(
                child: Text(
                  'Location: ${request['location'] ?? 'N/A'}',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),

          SizedBox(height: 10),

          // Required Date
          Row(
            children: [

              Icon(
                Icons.calendar_month,
                color: Colors.grey,
                size: 18,
              ),

              SizedBox(width: 8),

              Text(
                'Required: ${formatRequestDate(request['required_date'])}',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),

          // Note
          if (request['note'] != null &&
              request['note'].toString().trim().isNotEmpty) ...[

            SizedBox(height: 10),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Icon(
                  Icons.notes,
                  color: Colors.grey,
                  size: 18,
                ),

                SizedBox(width: 8),

                Expanded(
                  child: Text(
                    'Note: ${request['note']}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ],

          Divider(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Share feature coming soon'),
                    ),
                  );
                },
                icon: Icon(
                  Icons.share,
                  size: 17,
                ),
                label: Text('Share'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.black87,
                ),
              ),

              Text(
                request['status'] ?? 'Pending',
                style: TextStyle(
                  color: Colors.orange.shade800,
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

    final user = database.auth.currentUser;

    final userMetadata = user?.userMetadata ?? {};

    final userName = userMetadata['full_name'] ??
        userMetadata['name'] ??
        user?.email?.split('@').first ??
        'User';

    return SafeArea(
      child: RefreshIndicator(
        color: Color(0xFFC62828),
        onRefresh: () async {
          await loadProfile();
        },
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // User Information
              if (isLoadingProfile)

                Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFC62828),
                  ),
                )

              else ...[

                Text(
                  'Hello, $userName',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263238),
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  'Blood group: ${profile?.bloodGroup ?? 'Not available'}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

                if (profile != null) ...[

                  SizedBox(height: 5),

                  Text(
                    'Location: ${profile!.location}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),

                  if (profile!.lastDonation != null)
                    Text(
                      'Last Donation: ${profile!.lastDonation}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                ],

                if (profile == null)
                  Text(
                    'Please complete your profile',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFFC62828),
                    ),
                  ),
              ],

              SizedBox(height: 20),

              buildSearchBar(),

              SizedBox(height: 20),

              buildBanner(),

              SizedBox(height: 25),

              // Urgent Requests Heading
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Expanded(
                    child: Text(
                      'Urgent Requests Near You',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: loadPendingRequests,
                    icon: Icon(
                      Icons.refresh,
                      color: Color(0xFFC62828),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 5),

              Text(
                'Pending blood requests sorted by distance',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),

              SizedBox(height: 15),

              // Loading
              if (isLoadingRequests)

                Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: CircularProgressIndicator(
                      color: Color(0xFFC62828),
                    ),
                  ),
                )

              // No Requests
              else if (urgentRequests.isEmpty)

                Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: Column(
                      children: [

                        Icon(
                          Icons.bloodtype,
                          size: 55,
                          color: Colors.grey,
                        ),

                        SizedBox(height: 10),

                        Text(
                          'No Pending Requests Found',
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )

              // Real Requests
              else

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
