import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_service.dart';
import 'login_screen.dart';
import 'model/complete_profile.dart';
import 'service/complete_profile.dart';

const Color _red = Color(0xFFC62828);
const Color _darkRed = Color(0xFF8E0000);
const Color _softPink = Color(0xFFFFEBEE);
const Color _green = Color(0xFF43A047);
const Color _text = Color(0xFF263238);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;
  final profileService = CompleteProfileService();

  CompleteProfileModel? profile;

  bool isLoading = true;
  bool isAvailable = true;
  bool isSwitching = false;

  int donations = 0;
  int requests = 0;

  List<Map<String, dynamic>> history = [];

  static const int gapDays = 90;

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  // ---------------- DATA ----------------

  String get displayName {
    final user = supabase.auth.currentUser;
    final meta = user?.userMetadata ?? {};

    return meta['full_name']?.toString() ??
        meta['name']?.toString() ??
        user?.email?.split('@').first ??
        'User';
  }

  String get email => supabase.auth.currentUser?.email ?? '';

  String get initial {
    final n = displayName.trim();
    return n.isEmpty ? 'U' : n[0].toUpperCase();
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

  Future<void> loadAll() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      setState(() => isLoading = false);
      return;
    }

    // 1) Profile first (most important)
    try {
      final p = await profileService.getProfile(user.id);

      if (!mounted) return;

      setState(() {
        profile = p;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);
      showMessage('Error loading profile: $e', color: Colors.red);
      return;
    }

    // 2) Availability (needs the is_available column)
    try {
      final available = await profileService.getAvailability(user.id);
      if (mounted) setState(() => isAvailable = available);
    } catch (e) {
      debugPrint('Availability Error: $e');
    }

    // 3) Statistics
    try {
      final stats = await profileService.getStats(user.id);

      if (mounted) {
        setState(() {
          donations = stats['donations'] ?? 0;
          requests = stats['requests'] ?? 0;
        });
      }
    } catch (e) {
      debugPrint('Stats Error: $e');
    }

    // 4) History
    try {
      final h = await profileService.getDonationHistory(user.id);
      if (mounted) setState(() => history = h);
    } catch (e) {
      debugPrint('History Error: $e');
    }
  }

  // ---------------- ELIGIBILITY ----------------

  DateTime? get lastDonation {
    final v = profile?.lastDonation;
    if (v == null || v.isEmpty) return null;
    return DateTime.tryParse(v);
  }

  DateTime? get nextEligibleDate =>
      lastDonation?.add(const Duration(days: gapDays));

  int get daysLeft {
    final next = nextEligibleDate;
    if (next == null) return 0;

    final t = DateTime.now();
    final diff =
        next.difference(DateTime(t.year, t.month, t.day)).inDays;

    return diff > 0 ? diff : 0;
  }

  double get progress {
    final last = lastDonation;
    if (last == null) return 1;

    final t = DateTime.now();
    final elapsed =
        DateTime(t.year, t.month, t.day).difference(last).inDays;

    return (elapsed / gapDays).clamp(0.0, 1.0);
  }

  String formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String formatText(dynamic value) {
    final d = DateTime.tryParse(value?.toString() ?? '');
    return d == null ? 'N/A' : formatDate(d);
  }

  // ---------------- ACTIONS ----------------

  Future<void> toggleAvailability(bool value) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    setState(() {
      isAvailable = value;
      isSwitching = true;
    });

    try {
      await profileService.setAvailability(user.id, value);
    } catch (e) {
      if (!mounted) return;
      setState(() => isAvailable = !value);
      showMessage('Unable to update: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => isSwitching = false);
    }
  }

  Future<void> logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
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

  // EDIT PROFILE (bottom sheet)
  Future<void> openEditSheet() async {
    final user = supabase.auth.currentUser;

    if (user == null || profile == null) {
      showMessage('Please complete your profile first.');
      return;
    }

    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditProfileSheet(
        userId: user.id,
        name: displayName,
        email: email,
        profile: profile!,
        lastDonation: lastDonation,
        service: profileService,
        formatDate: formatDate,
      ),
    );

    if (updated == true) {
      await loadAll();
      showMessage('Profile updated successfully', color: Colors.green);
    }
  }

  // ---------------- UI PIECES ----------------

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: _text,
        ),
      ),
    );
  }

  // Top gradient header
  Widget buildHeader() {
    return Container(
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
          Container(
            height: 74,
            width: 74,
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
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: _red,
              ),
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                  ),
                ),
                if (profile != null) ...[
                  const SizedBox(height: 10),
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

          IconButton(
            onPressed: openEditSheet,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
            ),
            icon: const Icon(Icons.edit, color: Colors.white, size: 20),
            tooltip: 'Edit profile',
          ),
        ],
      ),
    );
  }

  Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: _softPink,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: _red),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: _text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildInfoCard() {
    final dob = profile == null ? null : DateTime.tryParse(profile!.dob);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: cardDecoration(),
      child: Column(
        children: [
          infoRow(Icons.phone, 'Phone', profile?.phone ?? 'N/A'),
          const Divider(height: 1),
          infoRow(Icons.location_on, 'Location', profile?.location ?? 'N/A'),
          const Divider(height: 1),
          infoRow(
            Icons.cake,
            'Date of Birth',
            dob == null ? 'N/A' : formatDate(dob),
          ),
        ],
      ),
    );
  }

  Widget buildEligibilityCard() {
    final canDonate = lastDonation == null || daysLeft == 0;

    final color = canDonate ? _green : const Color(0xFFEF6C00);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: canDonate ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                canDonate ? Icons.check_circle : Icons.hourglass_bottom,
                color: color,
              ),
              const SizedBox(width: 8),
              const Text(
                'Next Eligible Donation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _text,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            canDonate
                ? 'You can donate now'
                : formatDate(nextEligibleDate!),
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            lastDonation == null
                ? 'No previous donation recorded'
                : canDonate
                ? 'Last donated on ${formatDate(lastDonation!)}'
                : '$daysLeft days left',
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),

          const SizedBox(height: 14),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            '$gapDays-day donation gap',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: cardDecoration(),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: _text,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAvailability() {
    return Container(
      decoration: cardDecoration(),
      child: SwitchListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Available to Donate',
          style: TextStyle(fontWeight: FontWeight.bold, color: _text),
        ),
        subtitle: Text(
          isAvailable
              ? 'Others can find you in Search Donors'
              : 'You are hidden from Search Donors',
          style: const TextStyle(fontSize: 12.5),
        ),
        activeThumbColor: _red,
        value: isAvailable,
        onChanged: isSwitching ? null : toggleAvailability,
      ),
    );
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
      case 'confirmed':
        return _green;
      case 'completed':
      case 'fulfilled':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Widget historyCard(Map<String, dynamic> item) {
    final request = item['request_blood'] is Map
        ? Map<String, dynamic>.from(item['request_blood'])
        : <String, dynamic>{};

    final hospital = request['hospital']?.toString() ?? 'Hospital N/A';
    final group = request['blood_group']?.toString() ?? '';
    final status = item['status']?.toString() ?? 'Accepted';
    final color = statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: _softPink,
            child: Text(
              group.isEmpty ? '--' : group,
              style: const TextStyle(
                color: _red,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hospital,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: _text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${request['units'] ?? '-'} units - ${formatText(request['required_date'])}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: _red,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: _red))
          : RefreshIndicator(
        color: _red,
        onRefresh: loadAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildHeader(),

              const SizedBox(height: 16),

              if (profile == null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: cardDecoration(),
                  child: const Text(
                    'Your profile is not completed yet.',
                    style: TextStyle(color: _red),
                  ),
                )
              else ...[
                buildInfoCard(),

                const SizedBox(height: 16),

                buildEligibilityCard(),

                sectionTitle('My Statistics'),

                Row(
                  children: [
                    statCard(
                      'Donations',
                      donations.toString(),
                      Icons.bloodtype,
                      _red,
                    ),
                    statCard(
                      'Requests',
                      requests.toString(),
                      Icons.description,
                      Colors.blue,
                    ),
                    statCard(
                      'Available',
                      isAvailable ? 'Yes' : 'No',
                      Icons.favorite,
                      _green,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                buildAvailability(),

                sectionTitle('Donation History'),

                if (history.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: cardDecoration(),
                    child: Text(
                      'You have not accepted any requests yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  )
                else
                  ...history.map(historyCard),
              ],

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: logout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _red,
                    side: const BorderSide(color: _red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    'Logout',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}


// ---------------- EDIT SHEET ----------------
// Own widget so the controllers are disposed only when the sheet is gone.

class _EditProfileSheet extends StatefulWidget {
  final String userId;
  final String name;
  final String email;
  final CompleteProfileModel profile;
  final DateTime? lastDonation;
  final CompleteProfileService service;
  final String Function(DateTime) formatDate;

  const _EditProfileSheet({
    required this.userId,
    required this.name,
    required this.email,
    required this.profile,
    required this.lastDonation,
    required this.service,
    required this.formatDate,
  });

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameC;
  late final TextEditingController phoneC;
  late final TextEditingController locC;

  DateTime? donationDate;

  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    nameC = TextEditingController(text: widget.name);
    phoneC = TextEditingController(text: widget.profile.phone);
    locC = TextEditingController(text: widget.profile.location);
    donationDate = widget.lastDonation;
  }

  @override
  void dispose() {
    nameC.dispose();
    phoneC.dispose();
    locC.dispose();
    super.dispose();
  }

  InputDecoration deco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _red),
      filled: true,
      fillColor: const Color(0xFFFFF5F5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _red),
      ),
    );
  }

  Future<void> pickDate() async {
    final dob = DateTime.tryParse(widget.profile.dob);

    final picked = await showDatePicker(
      context: context,
      initialDate: donationDate ?? DateTime.now(),
      firstDate: dob ?? DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() => donationDate = picked);
    }
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      saving = true;
      error = null;
    });

    try {
      final newName = nameC.text.trim();

      if (newName != widget.name) {
        await widget.service.updateName(newName);
      }

      await widget.service.updateProfile(
        userId: widget.userId,
        phone: phoneC.text.trim(),
        location: locC.text.trim(),
        lastDonation: donationDate == null
            ? null
            : donationDate!.toIso8601String().split('T')[0],
        locationChanged: locC.text.trim() != widget.profile.location,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        saving = false;
        error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _text,
                ),
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: nameC,
                decoration: deco('Full Name', Icons.person),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Name cannot be empty'
                    : null,
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: phoneC,
                keyboardType: TextInputType.phone,
                decoration: deco('Phone Number', Icons.phone),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter phone number';
                  }
                  if (!RegExp(r'^[0-9]{11}$').hasMatch(v.trim())) {
                    return 'Enter valid 11-digit phone number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: locC,
                decoration: deco('Location', Icons.location_on),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter your location'
                    : null,
              ),

              const SizedBox(height: 14),

              // Last donation date
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: pickDate,
                child: InputDecorator(
                  decoration: deco(
                    'Last Donation Date (Optional)',
                    Icons.bloodtype,
                  ).copyWith(
                    suffixIcon: donationDate == null
                        ? const Icon(Icons.calendar_month, color: _red)
                        : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () =>
                          setState(() => donationDate = null),
                    ),
                  ),
                  child: Text(
                    donationDate == null
                        ? 'Not set'
                        : widget.formatDate(donationDate!),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Read-only
              TextFormField(
                initialValue: widget.email,
                readOnly: true,
                enabled: false,
                decoration: deco('Email (cannot be changed)', Icons.email),
              ),

              const SizedBox(height: 14),

              TextFormField(
                initialValue: widget.profile.bloodGroup,
                readOnly: true,
                enabled: false,
                decoration: deco(
                  'Blood Group (cannot be changed)',
                  Icons.water_drop,
                ),
              ),

              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ],

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: saving ? null : save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: saving
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.4,
                    ),
                  )
                      : const Text(
                    'Save Changes',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}