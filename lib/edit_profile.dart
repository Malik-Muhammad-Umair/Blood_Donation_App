
import 'package:flutter/material.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  int selectedIndex = 3;

  String name = 'Ali Raza';
  String email = 'ali@email.com';
  String phone = '03001234567';
  String location = 'Rawalpindi';
  String bloodGroup = 'O+';

  int donations = 4;
  int requests = 12;

  bool isAvailable = true;

  DateTime lastDonation = DateTime(2026, 11, 12);

  static const Color red = Color(0xFFC62828);
  static const Color softPink = Color(0xFFFFEBEE);
  static const Color green = Color(0xFF43A047);

  // DONATION ELIGIBILITY

  DateTime get nextEligibleDate {
    return lastDonation.add(Duration(days: 90));
  }

  int get daysLeft {
    final today = DateTime.now();

    final difference = nextEligibleDate
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;

    return difference > 0 ? difference : 0;
  }

  double get progress {
    final today = DateTime.now();

    final elapsed = DateTime(
      today.year,
      today.month,
      today.day,
    ).difference(lastDonation).inDays;

    return (elapsed / 90).clamp(0.0, 1.0);
  }

  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // EDIT PROFILE

  void editProfile() {

    final nameController = TextEditingController(text: name);
    final phoneController = TextEditingController(text: phone);
    final locationController = TextEditingController(text: location);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit Profile'),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),

                SizedBox(height: 15),

                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),

                SizedBox(height: 15),

                TextField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: 'Enter Your Location',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),

                SizedBox(height: 15),

                TextField(
                  controller: TextEditingController(text: email),
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
              ],
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {

                if (nameController.text.trim().isEmpty ||
                    phoneController.text.trim().isEmpty ||
                    locationController.text.trim().isEmpty) {
                  return;
                }

                if (!RegExp(r'^[0-9]{11}$')
                    .hasMatch(phoneController.text.trim())) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Enter valid 11-digit phone number'),
                    ),
                  );
                  return;
                }

                setState(() {
                  name = nameController.text.trim();
                  phone = phoneController.text.trim();
                  location = locationController.text.trim();
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Profile updated successfully'),
                  ),
                );
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      phoneController.dispose();
      locationController.dispose();
    });
  }

  // LOGOUT

  void logout() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Logout'),
          content: Text('Are you sure you want to logout?'),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(),
                  ),
                      (route) => false,
                );
              },
              child: Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  // BLOOD GROUP BADGE

  Widget bloodBadge() {
    return CircleAvatar(
      radius: 25,
      backgroundColor: red,
      child: Text(
        bloodGroup,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  // STATISTICS CARD

  Widget statsCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18, horizontal: 5),
          child: Column(
            children: [

              Icon(icon, color: color, size: 28),

              SizedBox(height: 8),

              Text(
                value,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 5),

              Text(
                title,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // DONATION HISTORY CARD

  Widget historyCard(String date, String hospital) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: softPink,
          child: Icon(
            Icons.bloodtype,
            color: red,
          ),
        ),

        title: Text(
          hospital,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),

        subtitle: Text(date),

        trailing: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Done',
            style: TextStyle(
              color: green,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // PROFILE UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // PROFILE HEADING

            Text(
              'My Profile',
              style: TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 15),

            // PROFILE INFORMATION

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),

                child: Row(
                  children: [

                    CircleAvatar(
                      radius: 38,
                      backgroundColor: softPink,
                      child: Icon(
                        Icons.person,
                        size: 45,
                        color: red,
                      ),
                    ),

                    SizedBox(width: 15),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 5),

                          Text(
                            email,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),

                          SizedBox(height: 5),

                          Row(
                            children: [
                              Icon(
                                Icons.phone,
                                size: 15,
                                color: red,
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  phone,
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 5),

                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 15,
                                color: red,
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  location,
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    bloodBadge(),
                  ],
                ),
              ),
            ),

            SizedBox(height: 15),

            // ELIGIBILITY CARD

            Card(
              color: softPink,
              child: Padding(
                padding: EdgeInsets.all(16),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      'Next Eligible Donation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 12),

                    Text(
                      formatDate(nextEligibleDate),
                      style: TextStyle(
                        color: red,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 5),

                    Text(
                      daysLeft == 0
                          ? '90-day calculation completed'
                          : '$daysLeft days left',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                    ),

                    SizedBox(height: 15),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 9,
                        backgroundColor: Colors.white,
                        valueColor: AlwaysStoppedAnimation<Color>(red),
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      '90-day donation eligibility estimate',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 15),

            // STATISTICS

            Text(
              'My Statistics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 5),

            Row(
              children: [

                statsCard(
                  'Donations',
                  donations.toString(),
                  Icons.bloodtype,
                  red,
                ),

                statsCard(
                  'Requests',
                  requests.toString(),
                  Icons.description,
                  Colors.blue,
                ),

                statsCard(
                  'Available',
                  isAvailable ? 'Yes' : 'No',
                  Icons.favorite,
                  green,
                ),
              ],
            ),

            SizedBox(height: 15),

            // AVAILABILITY

            Card(
              child: SwitchListTile(
                title: Text(
                  'Available to Donate',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Text(
                  isAvailable
                      ? 'You are available for donation'
                      : 'You are currently unavailable',
                ),

                activeThumbColor: red,
                value: isAvailable,

                onChanged: (value) {
                  setState(() {
                    isAvailable = value;
                  });
                },
              ),
            ),

            SizedBox(height: 20),

            // DONATION HISTORY

            Text(
              'Donation History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 8),

            historyCard(
              '12 Nov 2026',
              'PIMS Hospital',
            ),

            historyCard(
              '05 Aug 2026',
              'Shifa International',
            ),

            SizedBox(height: 20),

            // LOGOUT BUTTON

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: logout,
                icon: Icon(Icons.logout),
                label: Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: softPink,
                  foregroundColor: red,
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ),

            SizedBox(height: 20),
          ],
        ),
      ),

      // BOTTOM NAVIGATION

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: red,
        unselectedItemColor: Colors.grey,

        onTap: (index) {
          if (index == selectedIndex) return;

          setState(() {
            selectedIndex = index;
          });

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OtherScreen(
                title: [
                  'Home',
                  'Search Donors',
                  'Requests',
                  'Profile',
                ][index],
              ),
            ),
          );
        },

        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Requests',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// TEMPORARY OTHER SCREENS

class OtherScreen extends StatelessWidget {
  final String title;

  const OtherScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
      ),

      body: Center(
        child: Text(
          '$title Screen',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
