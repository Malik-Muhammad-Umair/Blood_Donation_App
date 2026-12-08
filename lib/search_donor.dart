
import 'package:flutter/material.dart';
import 'home.dart';

// APP COLORS
class AppColors {
  static const Color red = Color(0xFFC62828);
  static const Color pink = Color(0xFFFFCDD2);
  static const Color softPink = Color(0xFFFDEDEC);
  static const Color green = Color(0xFF43A047);
}

// DONOR MODEL
class Donor {
  String name;
  String bloodGroup;
  String city;
  double distance;
  bool available;
  bool requested;

  Donor({
    required this.name,
    required this.bloodGroup,
    required this.city,
    required this.distance,
    required this.available,
    this.requested = false,
  });
}

// SEARCH DONOR SCREEN
class SearchDonor extends StatefulWidget {
  const SearchDonor({super.key});

  @override
  State<SearchDonor> createState() => SearchDonorState();
}

class SearchDonorState extends State<SearchDonor> {

  String? selectedBloodGroup;
  String? selectedCity;

  bool availableOnly = false;

  // BLOOD GROUPS
  final List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  // CITIES
  final List<String> cities = [
    'Rawalpindi',
    'Islamabad',
    'Lahore',
  ];

  // DUMMY DONOR DATA
  final List<Donor> donors = [
    Donor(
      name: 'Ahmed K.',
      bloodGroup: 'O+',
      city: 'Rawalpindi',
      distance: 1.2,
      available: true,
    ),
    Donor(
      name: 'Sara M.',
      bloodGroup: 'O+',
      city: 'Rawalpindi',
      distance: 2.8,
      available: true,
    ),
    Donor(
      name: 'Bilal R.',
      bloodGroup: 'O-',
      city: 'Rawalpindi',
      distance: 4.0,
      available: true,
    ),
    Donor(
      name: 'Ali H.',
      bloodGroup: 'B+',
      city: 'Islamabad',
      distance: 3.5,
      available: true,
    ),
    Donor(
      name: 'Ayesha K.',
      bloodGroup: 'A+',
      city: 'Rawalpindi',
      distance: 7.5,
      available: false,
    ),
    Donor(
      name: 'Usman A.',
      bloodGroup: 'AB+',
      city: 'Lahore',
      distance: 8.0,
      available: true,
    ),
  ];

  // FILTER DONORS
  List<Donor> get filteredDonors {
    return donors.where((donor) {

      bool bloodMatch = selectedBloodGroup == null ||
          donor.bloodGroup == selectedBloodGroup;

      bool cityMatch = selectedCity == null ||
          donor.city == selectedCity;

      bool availabilityMatch = !availableOnly || donor.available;

      return bloodMatch && cityMatch && availabilityMatch;

    }).toList();
  }

  // SEARCH BUTTON
  void searchDonors() {
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donors found successfully'),
      ),
    );
  }

  // SEND REQUEST
  void sendRequest(Donor donor) {
    setState(() {
      donor.requested = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Blood request sent to ${donor.name}'),
        backgroundColor: AppColors.green,
      ),
    );
  }

  // BLOOD GROUP BADGE
  Widget bloodBadge(String group) {
    return CircleAvatar(
      radius: 25,
      backgroundColor: AppColors.red,
      child: Text(
        group,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  // SECTION TITLE
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // FILTER DROPDOWN
  Widget filterDropdown({
    required String title,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: title,
        prefixIcon: const Icon(
          Icons.filter_list,
          color: AppColors.red,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      items: [
        DropdownMenuItem<String>(
          value: null,
          child: Text('All $title'),
        ),
        ...items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }),
      ],
      onChanged: onChanged,
    );
  }

  // DONOR CARD
  Widget donorCard(Donor donor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [

            // BLOOD GROUP
            bloodBadge(donor.bloodGroup),

            const SizedBox(width: 12),

            // DONOR INFORMATION
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    donor.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 15,
                        color: AppColors.red,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          '${donor.distance} km - ${donor.city}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: donor.available
                            ? AppColors.green
                            : Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        donor.available
                            ? 'Available'
                            : 'Unavailable',
                        style: TextStyle(
                          fontSize: 12,
                          color: donor.available
                              ? AppColors.green
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Phone hidden until donor accepts',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 5),

            // REQUEST BUTTON
            SizedBox(
              width: 85,
              child: ElevatedButton(
                onPressed: donor.available && !donor.requested
                    ? () => sendRequest(donor)
                    : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                  ),
                ),
                child: Text(
                  donor.requested ? 'Sent' : 'Request',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MAIN UI
  @override
  Widget build(BuildContext context) {

    final results = filteredDonors;

    return Scaffold(

      // BODY
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // INTRODUCTION
            const Text(
              'Find Blood Donors',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Search for available donors near your location.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Search for available donors near your location.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),

            // BLOOD GROUP FILTER
            sectionTitle('Blood Group'),

            filterDropdown(
              title: 'Blood Group',
              value: selectedBloodGroup,
              items: bloodGroups,
              onChanged: (value) {
                setState(() {
                  selectedBloodGroup = value;
                });
              },
            ),

            // CITY FILTER
            sectionTitle('City / Area'),

            filterDropdown(
              title: 'City',
              value: selectedCity,
              items: cities,
              onChanged: (value) {
                setState(() {
                  selectedCity = value;
                });
              },
            ),

            // AVAILABILITY FILTER
            sectionTitle('Availability'),

            FilterChip(
              label: const Text('Available Only'),
              selected: availableOnly,
              showCheckmark: false,
              selectedColor: AppColors.pink,
              backgroundColor: AppColors.softPink,
              avatar: const Icon(
                Icons.check_circle,
                color: AppColors.green,
                size: 18,
              ),
              onSelected: (value) {
                setState(() {
                  availableOnly = value;
                });
              },
            ),

            const SizedBox(height: 20),

            // SEARCH BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: searchDonors,
                icon: const Icon(Icons.search),
                label: const Text('Search Donors'),
              ),
            ),

            const SizedBox(height: 22),

            // SEARCH RESULTS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  'Search Results',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  '${results.length} donors found',
                  style: const TextStyle(
                    color: AppColors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // DONOR LIST
            if (results.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 55,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No donors found',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...results.map((donor) => donorCard(donor)),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
