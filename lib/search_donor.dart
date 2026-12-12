import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

// APP COLORS
class AppColors {
  static const Color red = Color(0xFFC62828);
  static const Color darkRed = Color(0xFF8E0000);
  static const Color pink = Color(0xFFFFCDD2);
  static const Color softPink = Color(0xFFFDEDEC);
  static const Color green = Color(0xFF43A047);
  static const Color text = Color(0xFF263238);
}

// DONOR MODEL (built from the 'profiles' table)
class Donor {
  final String userId;
  final String bloodGroup;
  final String location;
  final String phone;
  final double? distance; // in km, null if unknown
  final bool available;

  Donor({
    required this.userId,
    required this.bloodGroup,
    required this.location,
    required this.phone,
    required this.distance,
    required this.available,
  });
}

// SEARCH DONOR SCREEN
class SearchDonor extends StatefulWidget {
  const SearchDonor({super.key});

  @override
  State<SearchDonor> createState() => SearchDonorState();
}

class SearchDonorState extends State<SearchDonor> {
  final supabase = Supabase.instance.client;

  String? selectedBloodGroup;
  String? selectedCity;
  bool availableOnly = false;

  bool isLoading = false;
  bool hasSearched = false;

  List<Donor> donors = [];

  double? myLat;
  double? myLng;

  // a donor can donate again after this many days
  static const int donationGapDays = 90;

  final List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-',
  ];

  final List<String> cities = [
    'Rawalpindi',
    'Islamabad',
    'Lahore',
  ];

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    await loadMyLocation();
    await searchDonors(showMessage: false);
  }

  Future<void> loadMyLocation() async {
    try {
      final me = supabase.auth.currentUser;
      if (me == null) return;

      final profile = await supabase
          .from('profiles')
          .select('latitude, longitude')
          .eq('user_id', me.id)
          .maybeSingle();

      if (profile != null) {
        myLat = (profile['latitude'] as num?)?.toDouble();
        myLng = (profile['longitude'] as num?)?.toDouble();
      }
    } catch (_) {}
  }

  double calcDistance(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    double rad(double d) => d * math.pi / 180;

    final dLat = rad(lat2 - lat1);
    final dLon = rad(lon2 - lon1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  bool isAvailable(String? lastDonation) {
    if (lastDonation == null || lastDonation.isEmpty) return true;
    final date = DateTime.tryParse(lastDonation);
    if (date == null) return true;
    return DateTime.now().difference(date).inDays >= donationGapDays;
  }

  // SEARCH (real data from Supabase)
  Future<void> searchDonors({bool showMessage = true}) async {
    setState(() => isLoading = true);

    try {
      final me = supabase.auth.currentUser;

      var query = supabase.from('profiles').select();

      if (selectedBloodGroup != null) {
        query = query.eq('blood_group', selectedBloodGroup!);
      }

      if (selectedCity != null) {
        query = query.ilike('location', '%$selectedCity%');
      }

      final response = await query;

      List<Donor> result = [];

      for (final row in List<Map<String, dynamic>>.from(response)) {
        final id = row['user_id']?.toString() ?? '';

        if (me != null && id == me.id) continue;

        final available = isAvailable(row['last_donation']?.toString());

        if (availableOnly && !available) continue;

        final lat = (row['latitude'] as num?)?.toDouble();
        final lng = (row['longitude'] as num?)?.toDouble();

        double? distance;
        if (myLat != null && myLng != null && lat != null && lng != null) {
          distance = calcDistance(myLat!, myLng!, lat, lng);
        }

        result.add(
          Donor(
            userId: id,
            bloodGroup: row['blood_group']?.toString() ?? '',
            location: row['location']?.toString() ?? '',
            phone: row['phone']?.toString() ?? '',
            distance: distance,
            available: available,
          ),
        );
      }

      // nearest first
      result.sort((a, b) {
        if (a.distance == null && b.distance == null) return 0;
        if (a.distance == null) return 1;
        if (b.distance == null) return -1;
        return a.distance!.compareTo(b.distance!);
      });

      if (!mounted) return;

      setState(() {
        donors = result;
        hasSearched = true;
        isLoading = false;
      });

      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${result.length} donors found')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading donors: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String? normalizePhone(String? phone) {
    if (phone == null || phone.trim().isEmpty) return null;

    String number = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (number.startsWith('0')) {
      number = '92${number.substring(1)}';
    } else if (number.startsWith('3')) {
      number = '92$number';
    }

    if (!number.startsWith('923') || number.length != 12) return null;

    return number;
  }

  // DIRECT CALL
  Future<void> callDonor(String? phone) async {
    final number = normalizePhone(phone);

    if (number == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid or missing phone number')),
      );
      return;
    }

    try {
      final ok = await launchUrl(
        Uri.parse('tel:+$number'),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) throw Exception('cannot launch');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open dialer')),
      );
    }
  }

  // CHAT (same as Home screen)
  Future<void> openWhatsApp(String? phone) async {
    if (phone == null || phone.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phone number not available')),
      );
      return;
    }

    final number = normalizePhone(phone);

    if (number == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Pakistani phone number')),
      );
      return;
    }

    final url = Uri.parse('https://wa.me/$number');

    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open WhatsApp')),
      );
    }
  }

  // ---------------- UI ----------------

  // HEADER BANNER
  Widget header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFE53935), AppColors.darkRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.red.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.water_drop_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Find Blood Donors',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Search for available donors near you',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FILTER DROPDOWN
  Widget filterDropdown({
    required String title,
    required IconData icon,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: title,
        prefixIcon: Icon(icon, color: AppColors.red),
        filled: true,
        fillColor: AppColors.softPink,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.red),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      items: [
        DropdownMenuItem<String>(
          value: null,
          child: Text('All $title'),
        ),
        ...items.map(
              (item) => DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }

  // FILTER CARD
  Widget filterCard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: filterDropdown(
                  title: 'Blood Group',
                  icon: Icons.bloodtype,
                  value: selectedBloodGroup,
                  items: bloodGroups,
                  onChanged: (v) => setState(() => selectedBloodGroup = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: filterDropdown(
                  title: 'City',
                  icon: Icons.location_city,
                  value: selectedCity,
                  items: cities,
                  onChanged: (v) => setState(() => selectedCity = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: const Text('Available Only'),
              selected: availableOnly,
              showCheckmark: false,
              selectedColor: AppColors.pink,
              backgroundColor: AppColors.softPink,
              side: BorderSide.none,
              avatar: const Icon(
                Icons.check_circle,
                color: AppColors.green,
                size: 18,
              ),
              onSelected: (v) => setState(() => availableOnly = v),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : () => searchDonors(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              icon: const Icon(Icons.search),
              label: const Text(
                'Search Donors',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SMALL INFO ROW
  Widget infoRow(IconData icon, String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Icon(icon, size: 15, color: color ?? Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                color: color ?? Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DONOR CARD
  Widget donorCard(Donor donor, int index) {
    final distanceText = donor.distance == null
        ? donor.location
        : '${donor.distance!.toStringAsFixed(1)} km away - ${donor.location}';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // BLOOD GROUP BADGE
              Container(
                height: 58,
                width: 58,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFE53935), AppColors.darkRed],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Text(
                  donor.bloodGroup,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Donor ${index + 1}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        // AVAILABILITY PILL
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: donor.available
                                ? AppColors.green.withValues(alpha: 0.12)
                                : Colors.grey.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: donor.available
                                    ? AppColors.green
                                    : Colors.grey,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                donor.available ? 'Available' : 'Unavailable',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: donor.available
                                      ? AppColors.green
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    infoRow(
                      Icons.location_on,
                      distanceText,
                      color: AppColors.red,
                    ),
                    infoRow(
                      Icons.phone,
                      donor.phone.isEmpty ? 'Not available' : donor.phone,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // CALL + CHAT BUTTONS
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => callDonor(donor.phone),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.call, size: 18),
                  label: const Text('Call'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => openWhatsApp(donor.phone),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.green,
                    side: const BorderSide(color: AppColors.green),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.message, size: 18),
                  label: const Text('Chat'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // MAIN UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      body: RefreshIndicator(
        color: AppColors.red,
        onRefresh: () => searchDonors(showMessage: false),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header(),

              filterCard(),

              const SizedBox(height: 22),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Search Results',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pink,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${donors.length} donors found',
                      style: const TextStyle(
                        color: AppColors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: CircularProgressIndicator(color: AppColors.red),
                  ),
                )
              else if (hasSearched && donors.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: Column(
                      children: [
                        Icon(Icons.search_off, size: 55, color: Colors.grey),
                        SizedBox(height: 10),
                        Text(
                          'No donors found',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...donors.asMap().entries.map(
                      (e) => donorCard(e.value, e.key),
                ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}