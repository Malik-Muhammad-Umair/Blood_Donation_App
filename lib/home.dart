import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'auth/auth_service.dart';
import 'profile.dart';
import 'history.dart';
import 'search_donor.dart';
import 'request_blood.dart';
import 'login_screen.dart';

import 'model/acceptrequestmodel.dart';
import 'model/complete_profile.dart';

import 'service/acceptrequestmodel.dart';
import 'service/complete_profile.dart';

const Color _red = Color(0xFFC62828);
const Color _darkRed = Color(0xFF8E0000);
const Color _text = Color(0xFF263238);
const Color _green = Color(0xFF2E7D32);

// Urgency look (Normal / Urgent / Critical)
class _Urgency {
  final String label;
  final Color color;
  final Color bg;
  final IconData icon;
  final bool solid;

  const _Urgency(this.label, this.color, this.bg, this.icon, this.solid);

  static _Urgency from(String? value) {
    switch ((value ?? '').trim().toLowerCase()) {
      case 'critical':
        return const _Urgency(
          'CRITICAL',
          Color(0xFFB71C1C),
          Color(0xFFFFEBEE),
          Icons.warning_amber_rounded,
          true,
        );
      case 'urgent':
        return const _Urgency(
          'URGENT',
          Color(0xFFEF6C00),
          Color(0xFFFFF3E0),
          Icons.bolt,
          false,
        );
      default:
        return const _Urgency(
          'NORMAL',
          Color(0xFF2E7D32),
          Color(0xFFE8F5E9),
          Icons.schedule,
          false,
        );
    }
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => Navigation_State();
}

class Navigation_State extends State<Home> {
  int currentindex = 0;

  final GlobalKey<CurvedNavigationBarState> navKey = GlobalKey();

  final profileService = CompleteProfileService();
  final database = Supabase.instance.client;
  final acceptService = AcceptRequestService();

  CompleteProfileModel? profile;

  bool isLoadingProfile = true;
  bool isLoadingRequests = true;

  List<Map<String, dynamic>> urgentRequests = [];

  // Accept button states
  final Set<String> processingIds = {};
  final Set<String> acceptedIds = {};

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // ---------- helpers ----------

  String get displayName {
    final user = database.auth.currentUser;
    final meta = user?.userMetadata ?? {};

    return meta['full_name']?.toString() ??
        meta['name']?.toString() ??
        user?.email?.split('@').first ??
        'User';
  }

  // First character of the user's name
  String get initial {
    final name = displayName.trim();
    return name.isEmpty ? 'U' : name[0].toUpperCase();
  }

  // Change tab (also moves the curved nav bar)
  void goToTab(int index) {
    if (navKey.currentState != null) {
      navKey.currentState!.setPage(index);
    } else {
      setState(() {
        currentindex = index;
      });
    }
  }

  void showMessage(String message, {Color? color}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // Fetch User Profile
  Future<void> loadProfile() async {
    final user = database.auth.currentUser;

    if (user == null) {
      if (!mounted) return;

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
        isLoadingRequests = true;
      });

      await loadPendingRequests();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingProfile = false;
        isLoadingRequests = false;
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

    double dLat = (lat2 - lat1) * math.pi / 180;
    double dLon = (lon2 - lon1) * math.pi / 180;

    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  // Fetch All Pending Requests (except the ones I already accepted)
  Future<void> loadPendingRequests() async {
    if (profile == null) {
      if (!mounted) return;

      setState(() {
        isLoadingRequests = false;
      });
      return;
    }

    if (mounted) {
      setState(() {
        isLoadingRequests = true;
      });
    }

    try {
      final user = database.auth.currentUser;

      final response = await database
          .from('request_blood')
          .select()
          .eq('status', 'Pending');

      // Requests this donor has already accepted
      Set<String> alreadyAccepted = {};

      if (user != null) {
        final accepted = await database
            .from('request_acceptances')
            .select('request_id')
            .eq('donor_id', user.id)
            .eq('status', 'Accepted');

        alreadyAccepted = List<Map<String, dynamic>>.from(accepted)
            .map((row) => row['request_id'].toString())
            .toSet();
      }

      List<Map<String, dynamic>> requests =
      List<Map<String, dynamic>>.from(response);

      List<Map<String, dynamic>> validRequests = [];

      double? donorLatitude = double.tryParse(profile!.latitude.toString());
      double? donorLongitude = double.tryParse(profile!.longitude.toString());

      if (donorLatitude == null || donorLongitude == null) {
        throw Exception('Invalid donor location');
      }

      for (var request in requests) {
        // hide accepted requests
        if (alreadyAccepted.contains(request['id'].toString())) {
          continue;
        }

        double? requestLatitude =
        double.tryParse(request['latitude'].toString());
        double? requestLongitude =
        double.tryParse(request['longitude'].toString());

        if (requestLatitude == null || requestLongitude == null) {
          continue;
        }

        request['distance'] = calculateDistance(
          donorLatitude,
          donorLongitude,
          requestLatitude,
          requestLongitude,
        );

        validRequests.add(request);
      }

      // Nearest first
      validRequests.sort((a, b) {
        return (a['distance'] as double).compareTo(b['distance'] as double);
      });

      if (!mounted) return;

      setState(() {
        urgentRequests = validRequests;
        isLoadingRequests = false;
      });
    } catch (e) {
      debugPrint('Request Fetch Error: $e');

      if (!mounted) return;

      setState(() {
        isLoadingRequests = false;
      });

      showMessage('Unable to load requests: $e');
    }
  }

  // Days left before next donation (0 = eligible)
  int remainingDonationDays() {
    final value = profile?.lastDonation;

    if (value == null || value.toString().trim().isEmpty) return 0;

    final last = DateTime.tryParse(value.toString());
    if (last == null) return 0;

    final today = DateTime.now();

    final passed = DateTime(today.year, today.month, today.day)
        .difference(DateTime(last.year, last.month, last.day))
        .inDays;

    return passed >= 90 ? 0 : 90 - passed;
  }

  // Check Blood Donation Eligibility
  bool checkDonationEligibility() {
    final lastDonationValue = profile?.lastDonation;

    if (lastDonationValue != null &&
        lastDonationValue.toString().trim().isNotEmpty &&
        DateTime.tryParse(lastDonationValue.toString()) == null) {
      showMessage(
        'Invalid last donation date in your profile.',
        color: Colors.red,
      );
      return false;
    }

    final remaining = remainingDonationDays();

    if (remaining > 0) {
      showMessage(
        'You cannot donate yet. Please wait $remaining more days.',
        color: Colors.red,
      );
      return false;
    }

    return true;
  }

  // Accept Blood Request
  Future<void> acceptBloodRequest(Map<String, dynamic> request) async {
    final user = database.auth.currentUser;

    if (user == null) {
      showMessage('Please login first.');
      return;
    }

    if (profile == null) {
      showMessage('Please complete your profile first.');
      return;
    }

    if (!checkDonationEligibility()) {
      return;
    }

    String donorPhone = profile!.phone.toString().trim();

    if (donorPhone.isEmpty || donorPhone == 'null') {
      showMessage(
        'Please add your phone number in your profile.',
        color: Colors.red,
      );
      return;
    }

    String requestId = request['id']?.toString() ?? '';

    if (requestId.isEmpty || requestId == 'null') {
      showMessage('Invalid request ID', color: Colors.red);
      return;
    }

    final userMetadata = user.userMetadata ?? {};

    String donorName = userMetadata['full_name']?.toString() ??
        userMetadata['name']?.toString() ??
        user.email?.split('@').first ??
        'Donor';

    setState(() {
      processingIds.add(requestId);
    });

    try {
      final acceptModel = AcceptRequestModel(
        requestId: requestId,
        donorId: user.id,
        donorName: donorName,
        donorPhone: donorPhone,
      );

      await acceptService.acceptRequest(acceptModel);

      if (!mounted) return;

      // Button turns green
      setState(() {
        processingIds.remove(requestId);
        acceptedIds.add(requestId);
      });

      showMessage(
        'Blood request accepted successfully.',
        color: Colors.green,
      );

      // Let the user see the green button, then remove the card
      await Future.delayed(const Duration(milliseconds: 1400));

      if (!mounted) return;

      setState(() {
        acceptedIds.remove(requestId);
        urgentRequests.removeWhere(
              (r) => r['id']?.toString() == requestId,
        );
      });
    } on PostgrestException catch (e) {
      if (!mounted) return;

      setState(() {
        processingIds.remove(requestId);
      });

      debugPrint('Supabase Error: ${e.message} | Code: ${e.code}');

      if (e.code == '23505') {
        showMessage(
          'You have already accepted this request.',
          color: Colors.orange,
        );
      } else {
        showMessage(
          'Unable to accept request: ${e.message}',
          color: Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        processingIds.remove(requestId);
      });

      debugPrint('Accept Request Error: $e');

      String errorMessage = e.toString();

      if (errorMessage.contains('duplicate key') ||
          errorMessage.contains('23505')) {
        errorMessage = 'You have already accepted this request.';
      }

      showMessage('Something went wrong: $errorMessage', color: Colors.red);
    }
  }

  // Open WhatsApp
  Future<void> openWhatsApp(String? phone) async {
    if (phone == null || phone.trim().isEmpty) {
      showMessage('Phone number not available');
      return;
    }

    String number = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (number.startsWith('0')) {
      number = '92${number.substring(1)}';
    } else if (number.startsWith('3')) {
      number = '92$number';
    }

    if (!number.startsWith('923') || number.length != 12) {
      showMessage('Invalid Pakistani phone number');
      return;
    }

    final url = Uri.parse('https://wa.me/$number');

    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      showMessage('Unable to open WhatsApp');
    }
  }

  // Logout confirmation
  Future<void> confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Logout',
              style: TextStyle(color: _red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await AuthService().signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
    );
  }

  // Drawer section label
  Widget drawerLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade500,
        ),
      ),
    );
  }

  // Drawer item
  Widget drawerItem(
      IconData icon,
      String title,
      bool selected,
      VoidCallback onTap,
      ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFFEBEE) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        leading: Icon(
          icon,
          size: 22,
          color: selected ? _red : Colors.grey.shade700,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected ? _red : _text,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  // Drawer
  Widget buildDrawer() {
    final user = database.auth.currentUser;

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 24,
              20,
              22,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE53935), _darkRed],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 68,
                  width: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 3,
                    ),
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: _red,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  user?.email ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                  ),
                ),

                if (profile != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.water_drop,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Blood Group ${profile!.bloodGroup}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Menu
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 6),
              children: [
                drawerLabel('MENU'),

                drawerItem(
                  Icons.home_rounded,
                  'Home',
                  currentindex == 0,
                      () {
                    Navigator.pop(context);
                    goToTab(0);
                  },
                ),

                drawerItem(
                  Icons.add_circle_outline,
                  'Request Blood',
                  currentindex == 1,
                      () {
                    Navigator.pop(context);
                    goToTab(1);
                  },
                ),

                drawerItem(
                  Icons.search,
                  'Find Donor',
                  currentindex == 2,
                      () {
                    Navigator.pop(context);
                    goToTab(2);
                  },
                ),

                drawerItem(
                  Icons.history,
                  'My History',
                  currentindex == 3,
                      () {
                    Navigator.pop(context);
                    goToTab(3);
                  },
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                  child: Divider(height: 1),
                ),

                drawerLabel('ACCOUNT'),

                drawerItem(
                  Icons.person_outline,
                  'My Profile',
                  false,
                      () async {
                    Navigator.pop(context);

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfileScreen(),
                      ),
                    );

                    // profile may have been edited
                    loadProfile();
                  },
                ),


              ],
            ),
          ),

          const Divider(height: 1),

          // Logout
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: confirmLogout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _red,
                    side: const BorderSide(color: _red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.logout, size: 19),
                  label: const Text(
                    'Logout',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- UI pieces ----------------

  // Greeting + profile summary
  Widget buildGreeting(String userName) {
    final remaining = remainingDonationDays();
    final eligible = remaining == 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 58,
                width: 58,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFE53935), _darkRed],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Text(
                  profile?.bloodGroup ?? '--',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: _text,
                      ),
                    ),
                    if (profile != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 14,
                              color: _red,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                profile!.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (profile == null)
            const Text(
              'Please complete your profile',
              style: TextStyle(fontSize: 13, color: _red),
            )
          else
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: eligible
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        eligible
                            ? Icons.check_circle
                            : Icons.hourglass_bottom,
                        size: 15,
                        color: eligible ? _green : const Color(0xFFEF6C00),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        eligible
                            ? 'Eligible to donate'
                            : 'Eligible in $remaining days',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color:
                          eligible ? _green : const Color(0xFFEF6C00),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (profile!.lastDonation != null &&
                    profile!.lastDonation!.isNotEmpty)
                  Text(
                    'Last donation: ${formatRequestDate(profile!.lastDonation)}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  // Promotional Banner
  Widget buildBanner() {
    return Container(
      height: 150,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFFE53935), _darkRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: _red.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Donate Blood,\nSave Lives',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'One donation can save up to 3 lives.',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.volunteer_activism,
              color: Colors.white,
              size: 56,
            ),
          ),
        ],
      ),
    );
  }

  // Search Donor shortcut
  Widget buildSearchBar() {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => goToTab(2),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: Colors.grey),
            SizedBox(width: 12),
            Text(
              'Find blood donor',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),
            Spacer(),
            Icon(Icons.tune, color: _red),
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

  // Urgency pill
  Widget urgencyPill(_Urgency u) {
    final fg = u.solid ? Colors.white : u.color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: u.solid ? u.color : u.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(u.icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            u.label,
            style: TextStyle(
              color: fg,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }

  // Small chip
  Widget infoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Detail row
  Widget detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey.shade500, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13, color: _text),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Accept button (red -> spinner -> green)
  Widget buildAcceptButton(Map<String, dynamic> request) {
    final id = request['id']?.toString() ?? '';
    final processing = processingIds.contains(id);
    final accepted = acceptedIds.contains(id);

    return ElevatedButton(
      onPressed: (processing || accepted)
          ? null
          : () => acceptBloodRequest(request),
      style: ElevatedButton.styleFrom(
        backgroundColor: accepted ? _green : _red,
        foregroundColor: Colors.white,
        disabledBackgroundColor: accepted ? _green : _red,
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 46),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: processing
            ? const SizedBox(
          key: ValueKey('loading'),
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.4,
          ),
        )
            : accepted
            ? const Row(
          key: ValueKey('accepted'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 20),
            SizedBox(width: 8),
            Text(
              'Accepted',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        )
            : const Text(
          'Accept Request',
          key: ValueKey('idle'),
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // Urgent Request Card
  Widget buildRequestCard(Map<String, dynamic> request) {
    double distance = double.tryParse(request['distance'].toString()) ?? 0.0;

    final urgency = _Urgency.from(request['urgency']?.toString());

    final hasNote = request['note'] != null &&
        request['note'].toString().trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Urgency color strip
              Container(width: 6, color: urgency.color),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 54,
                            width: 54,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: urgency.bg,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: urgency.color,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              request['blood_group']?.toString() ?? '--',
                              style: TextStyle(
                                color: urgency.color,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${request['units']} Units needed',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: _text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.local_hospital,
                                      size: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        request['hospital']?.toString() ??
                                            'Hospital not specified',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          urgencyPill(urgency),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          infoChip(
                            Icons.near_me,
                            '${distance.toStringAsFixed(1)} km away',
                            const Color(0xFF1565C0),
                          ),
                          infoChip(
                            Icons.calendar_month,
                            formatRequestDate(request['required_date']),
                            const Color(0xFF6A1B9A),
                          ),
                        ],
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1),
                      ),

                      detailRow(
                        Icons.person,
                        'Patient',
                        request['patient_name']?.toString() ?? 'N/A',
                      ),
                      detailRow(
                        Icons.phone,
                        'Phone',
                        request['phone']?.toString() ?? 'Not available',
                      ),
                      detailRow(
                        Icons.location_city,
                        'Location',
                        request['location']?.toString() ?? 'N/A',
                      ),
                      if (hasNote)
                        detailRow(
                          Icons.notes,
                          'Note',
                          request['note'].toString(),
                        ),

                      const SizedBox(height: 6),

                      Row(
                        children: [
                          // WhatsApp Button
                          SizedBox(
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                openWhatsApp(request['phone']?.toString());
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.green,
                                side: const BorderSide(color: Colors.green),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              icon: const Icon(Icons.message, size: 18),
                              label: const Text('Chat'),
                            ),
                          ),

                          const SizedBox(width: 10),

                          // Accept Button
                          Expanded(child: buildAcceptButton(request)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Home Screen
  Widget buildHome() {
    final user = database.auth.currentUser;
    final userMetadata = user?.userMetadata ?? {};

    final userName = userMetadata['full_name']?.toString() ??
        userMetadata['name']?.toString() ??
        user?.email?.split('@').first ??
        'User';

    return SafeArea(
      child: RefreshIndicator(
        color: _red,
        onRefresh: loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLoadingProfile)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: _red),
                  ),
                )
              else
                buildGreeting(userName),

              const SizedBox(height: 18),

              buildSearchBar(),

              const SizedBox(height: 18),

              buildBanner(),

              const SizedBox(height: 26),

              // Urgent Requests Heading
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Urgent Requests Near You',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: _text,
                      ),
                    ),
                  ),
                  if (!isLoadingRequests)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${urgentRequests.length}',
                        style: const TextStyle(
                          color: _red,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  IconButton(
                    onPressed: loadPendingRequests,
                    icon: const Icon(Icons.refresh, color: _red),
                  ),
                ],
              ),

              Text(
                'Pending blood requests sorted by distance',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),

              const SizedBox(height: 14),

              // Urgency legend
              Row(
                children: [
                  for (final label in ['normal', 'urgent', 'critical'])
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Row(
                        children: [
                          Container(
                            height: 10,
                            width: 10,
                            decoration: BoxDecoration(
                              color: _Urgency.from(label).color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            label[0].toUpperCase() + label.substring(1),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 14),

              if (isLoadingRequests)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: CircularProgressIndicator(color: _red),
                  ),
                )
              else if (urgentRequests.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      children: [
                        Icon(
                          Icons.bloodtype,
                          size: 55,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No Pending Requests Found',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  itemCount: urgentRequests.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final request = urgentRequests[index];

                    return KeyedSubtree(
                      key: ValueKey(request['id']),
                      child: buildRequestCard(request),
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
      appBar: AppBar(
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (context) => Padding(
            padding: const EdgeInsets.all(9),
            child: GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.6),
                    width: 2,
                  ),
                ),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: _red,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Blood Donation',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),

      ),

      drawer: buildDrawer(),

      body: currentindex == 0
          ? buildHome()
          : currentindex == 1
          ? RequestBlood()
          : currentindex == 2
          ? SearchDonor()
          : MyHistory(),

      // Bottom navigation bar (unchanged)
      bottomNavigationBar: CurvedNavigationBar(
        key: navKey,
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