import 'package:BloodDonation/service/request_blood.dart';
import 'package:BloodDonation/service/complete_profile.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model/request_blood.dart';
import 'home.dart';

const Color _primary = Color(0xFFC62828);
const Color _primaryDark = Color(0xFF8E1B1B);
const Color _soft = Color(0xFFFDECEC);
const Color _bg = Color(0xFFFFF7F6);
const Color _ink = Color(0xFF263238);
const Color _muted = Color(0xFF78858B);

class RequestBlood extends StatefulWidget {
  const RequestBlood({super.key});

  @override
  State<RequestBlood> createState() => RequestBloodState();
}

class RequestBloodState extends State<RequestBlood> {
  final _formKey = GlobalKey<FormState>();

  final patientController = TextEditingController();
  final phoneController = TextEditingController();
  final unitsController = TextEditingController();
  final hospitalController = TextEditingController();
  final cityController = TextEditingController();
  final noteController = TextEditingController();

  final RequestBloodService requestService = RequestBloodService();
  final CompleteProfileService profileService = CompleteProfileService();

  final geo.Geocoding geocoding = geo.Geocoding();

  String? selectedBloodGroup;
  String selectedUrgency = 'Normal';
  DateTime? selectedDate;

  bool isLoading = false;
  bool isProfileLoading = true;

  final List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // Fetch phone number from Complete Profile
  Future<void> loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      setState(() => isProfileLoading = false);
      return;
    }

    try {
      final profile = await profileService.getProfile(user.id);

      if (!mounted) return;

      if (profile != null) {
        phoneController.text = profile.phone ?? '';
      }
    } catch (e) {
      debugPrint('Profile Fetch Error: $e');
    } finally {
      if (mounted) {
        setState(() => isProfileLoading = false);
      }
    }
  }

  Future<void> selectDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted) return;

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  void showMessage(String text, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> postRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedBloodGroup == null || selectedDate == null) {
      showMessage('Please select blood group and required date', Colors.red);
      return;
    }

    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      showMessage('Please login first', _ink);
      return;
    }

    setState(() => isLoading = true);

    try {
      List<geo.Location> locations = await geocoding.locationFromAddress(
        cityController.text.trim(),
      );

      if (locations.isEmpty) {
        throw Exception('Location not found. Please enter a valid address.');
      }

      final request = RequestBloodModel(
        userId: user.id,
        patientName: patientController.text.trim(),
        phone: phoneController.text.trim(),
        bloodGroup: selectedBloodGroup!,
        units: double.parse(unitsController.text.trim()),
        hospital: hospitalController.text.trim(),
        location: cityController.text.trim(),
        latitude: locations.first.latitude,
        longitude: locations.first.longitude,
        urgency: selectedUrgency,
        requiredDate: selectedDate!,
        note: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
      );

      await requestService.createRequest(request);

      if (!mounted) return;

      showMessage('Blood request posted successfully - Pending', Colors.green);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Home()),
      );
    } catch (e) {
      debugPrint('Request Blood Error: $e');

      if (!mounted) return;

      showMessage('Failed to post request: $e', Colors.red);
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    patientController.dispose();
    phoneController.dispose();
    unitsController.dispose();
    hospitalController.dispose();
    cityController.dispose();
    noteController.dispose();
    super.dispose();
  }

  // ---------------- UI helpers ----------------

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _muted, fontSize: 14),
      floatingLabelStyle: const TextStyle(color: _primary),
      prefixIcon: Icon(icon, color: _primary, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: _bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      enabledBorder: _border(const Color(0xFFF1DADA)),
      focusedBorder: _border(_primary, 1.6),
      errorBorder: _border(Colors.red),
      focusedErrorBorder: _border(Colors.red, 1.6),
    );
  }

  Widget inputField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
    Widget? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator ??
                (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter ${label.toLowerCase()}';
              }
              return null;
            },
        decoration: _decoration(label, icon, suffix: suffix),
      ),
    );
  }

  Widget sectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12C62828),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _ink,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget header() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primary, _primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Request blood',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Enter the patient details to find a donor.',
                  style: TextStyle(fontSize: 13, color: Color(0xE6FFFFFF)),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Icon(Icons.bloodtype, size: 52, color: Colors.white),
        ],
      ),
    );
  }

  // Blood group grid (replaces dropdown)
  Widget bloodGroupPicker() {
    return FormField<String>(
      initialValue: selectedBloodGroup,
      validator: (value) =>
      value == null ? 'Please select blood group' : null,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.6,
              children: bloodGroups.map((group) {
                final selected = selectedBloodGroup == group;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    setState(() => selectedBloodGroup = group);
                    field.didChange(group);
                  },
                  child: Ink(
                    decoration: BoxDecoration(
                      color: selected ? _primary : _soft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        group,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: selected ? Colors.white : _primary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 14),
          ],
        );
      },
    );
  }

  Widget urgencyOption(String title, Color color, IconData icon) {
    final selected = selectedUrgency == title;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => selectedUrgency = title),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? color : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color),
            ),
            child: Column(
              children: [
                Icon(icon, size: 20, color: selected ? Colors.white : color),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget dateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: selectDate,
        child: InputDecorator(
          isEmpty: selectedDate == null,
          decoration: _decoration('Required date', Icons.calendar_today),
          child: selectedDate == null
              ? null
              : Text(
            '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                header(),
                sectionCard('Patient', [
                  inputField(
                    label: 'Patient name',
                    icon: Icons.person,
                    controller: patientController,
                  ),
                  inputField(
                    label: 'Contact number',
                    icon: Icons.phone,
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter contact number';
                      }
                      if (!RegExp(r'^03[0-9]{9}$').hasMatch(value.trim())) {
                        return 'Enter valid 11 digit phone number';
                      }
                      return null;
                    },
                    suffix: isProfileLoading
                        ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _primary,
                        ),
                      ),
                    )
                        : const Icon(Icons.edit, color: _muted, size: 18),
                  ),
                ]),
                sectionCard('Blood needed', [
                  bloodGroupPicker(),
                  inputField(
                    label: 'Units needed',
                    icon: Icons.water_drop,
                    controller: unitsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter units needed';
                      }
                      final units = double.tryParse(value.trim());
                      if (units == null || units <= 0) {
                        return 'Enter a valid number of units';
                      }
                      return null;
                    },
                  ),
                  Row(
                    children: [
                      urgencyOption('Normal', const Color(0xFF2E7D32),
                          Icons.schedule),
                      urgencyOption('Urgent', const Color(0xFFB45309),
                          Icons.priority_high),
                      urgencyOption('Critical', _primary, Icons.emergency),
                    ],
                  ),
                  const SizedBox(height: 12),
                ]),
                sectionCard('Where and when', [
                  inputField(
                    label: 'Hospital name',
                    icon: Icons.local_hospital,
                    controller: hospitalController,
                  ),
                  inputField(
                    label: 'City / Location',
                    icon: Icons.location_on,
                    controller: cityController,
                  ),
                  dateField(),
                  inputField(
                    label: 'Note (optional)',
                    icon: Icons.note_alt_outlined,
                    controller: noteController,
                    maxLines: 2,
                    validator: (_) => null,
                  ),
                ]),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: isLoading ? null : postRequest,
                    icon: isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.send),
                    label: Text(
                      isLoading ? 'Posting request' : 'Post request',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}