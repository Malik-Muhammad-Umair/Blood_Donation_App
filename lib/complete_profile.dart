
import 'package:BloodDonation/service/complete_profile.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/complete_profile.dart';
// import '../service/complete_profile_service.dart';
import 'home.dart';

class CompleteProfile extends StatefulWidget {
  @override
  State<CompleteProfile> createState() => CompleteProfileState();
}

class CompleteProfileState extends State<CompleteProfile> {

  final formKey = GlobalKey<FormState>();

  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  final donationController = TextEditingController();

  final CompleteProfileService profileService = CompleteProfileService();

  String? selectedBloodGroup;

  DateTime? dob;
  DateTime? lastDonation;

  Position? currentPosition;
  bool isGettingLocation = false;
  bool isLoading = false;

  final List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-',
    'AB+', 'AB-', 'O+', 'O-',
  ];

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> selectDate(bool isDOB) async {
    final today = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: isDOB
          ? (dob ?? DateTime(2000, 1, 1))
          : (lastDonation ?? today),
      firstDate: DateTime(1900),
      lastDate: today,
    );

    if (pickedDate != null) {
      setState(() {
        if (isDOB) {
          dob = pickedDate;
          dobController.text = formatDate(pickedDate);
        } else {
          lastDonation = pickedDate;
          donationController.text = formatDate(pickedDate);
        }
      });
    }
  }

  Future<void> getCurrentLocation() async {

    bool serviceEnabled =
    await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enable location services')),
      );
      return;
    }

    LocationPermission permission =
    await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location permission denied')),
      );
      return;
    }

    setState(() {
      isGettingLocation = true;
    });

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        currentPosition = position;
        isGettingLocation = false;
      });

    } catch (e) {
      setState(() {
        isGettingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to get location')),
      );

      debugPrint(e.toString());
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 22, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Color(0xFF263238),
        ),
      ),
    );
  }

  Widget dateField(
      String title,
      IconData icon,
      TextEditingController controller,
      VoidCallback onTap, {
        bool required = false,
      }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: title,
        prefixIcon: Icon(icon),
        suffixIcon: Icon(
          Icons.calendar_month,
          color: Color(0xFFC62828),
        ),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return 'Please select $title';
        }
        return null;
      },
    );
  }

  // Save Profile to Supabase
  Future<void> saveProfile() async {

    if (!formKey.currentState!.validate()) {
      return;
    }

    if (selectedBloodGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select blood group')),
      );
      return;
    }

    if (currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please get your current location')),
      );
      return;
    }

    if (lastDonation != null &&
        dob != null &&
        lastDonation!.isBefore(dob!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Donation date cannot be before birth date'),
        ),
      );
      return;
    }

    // Get Logged In User ID
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please login first')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      // Create Model Object
      final profile = CompleteProfileModel(
        userId: user.id,
        bloodGroup: selectedBloodGroup!,
        phone: phoneController.text.trim(),
        latitude: currentPosition!.latitude,
        longitude: currentPosition!.longitude,
        dob: dob!.toIso8601String().split('T')[0],
        lastDonation: lastDonation == null
            ? null
            : lastDonation!.toIso8601String().split('T')[0],
      );

      // Call Service
      await profileService.createProfile(profile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile completed successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate to Home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => Home(),
        ),
      );

    } catch (e) {

      debugPrint('Profile Error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save profile: $e'),
          backgroundColor: Colors.red,
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    dobController.dispose();
    donationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Complete Profile"),
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
      ),

      body: SafeArea(
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Center(
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: Color(0xFFFFEBEE),
                    child: Icon(
                      Icons.person,
                      size: 48,
                      color: Color(0xFFC62828),
                    ),
                  ),
                ),

                SizedBox(height: 15),

                Center(
                  child: Text(
                    'Complete Your Profile',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                SizedBox(height: 5),

                Center(
                  child: Text(
                    'Add your information to continue',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ),

                sectionTitle('Blood Group'),

                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: bloodGroups.map((group) {
                    bool selected = selectedBloodGroup == group;

                    return ChoiceChip(
                      label: Text(group),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: Color(0xFFC62828),
                      backgroundColor: Color(0xFFFFEBEE),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (value) {
                        setState(() {
                          selectedBloodGroup =
                          value ? group : null;
                        });
                      },
                    );
                  }).toList(),
                ),

                sectionTitle('Personal Information'),

                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    hintText: '03XXXXXXXXX',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter phone number';
                    }

                    if (!RegExp(r'^[0-9]{11}$')
                        .hasMatch(value.trim())) {
                      return 'Enter valid 11-digit phone number';
                    }

                    return null;
                  },
                ),

                SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [

                      Icon(
                        Icons.location_on,
                        size: 35,
                        color: Color(0xFFC62828),
                      ),

                      SizedBox(height: 10),

                      Text(
                        currentPosition == null
                            ? 'Location not selected'
                            : 'Location fetched successfully',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 10),

                      if (currentPosition != null)
                        Text(
                          'Latitude: ${currentPosition!.latitude}\n'
                              'Longitude: ${currentPosition!.longitude}',
                          textAlign: TextAlign.center,
                        ),

                      SizedBox(height: 12),

                      ElevatedButton.icon(
                        onPressed: isGettingLocation
                            ? null
                            : getCurrentLocation,
                        icon: Icon(Icons.my_location),
                        label: Text(
                          isGettingLocation
                              ? 'Getting Location...'
                              : 'Get Current Location',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFC62828),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                dateField(
                  'Date of Birth',
                  Icons.cake,
                  dobController,
                      () => selectDate(true),
                  required: true,
                ),

                SizedBox(height: 20),

                dateField(
                  'Last Donation Date (Optional)',
                  Icons.bloodtype,
                  donationController,
                      () => selectDate(false),
                ),

                SizedBox(height: 35),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFC62828),
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),

                    onPressed: isLoading ? null : saveProfile,

                    child: isLoading
                        ? CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Save & Continue'),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
