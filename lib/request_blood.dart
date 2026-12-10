
import 'package:BloodDonation/service/request_blood.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model/request_blood.dart';
import 'home.dart';

class RequestBlood extends StatefulWidget {
  const RequestBlood({super.key});

  @override
  State<RequestBlood> createState() => RequestBloodState();
}

class RequestBloodState extends State<RequestBlood> {

  final _formKey = GlobalKey<FormState>();

  final patientController = TextEditingController();
  final unitsController = TextEditingController();
  final hospitalController = TextEditingController();
  final cityController = TextEditingController();
  final noteController = TextEditingController();

  final RequestBloodService requestService = RequestBloodService();

  final geo.Geocoding geocoding = geo.Geocoding();

  String? selectedBloodGroup;
  String selectedUrgency = 'Normal';
  DateTime? selectedDate;

  bool isLoading = false;

  final List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  Future<void> selectDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFFC62828),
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
      setState(() {
        selectedDate = date;
      });
    }
  }

  Widget inputField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator ?? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $hint';
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: Colors.grey,
          size: 20,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 14,
        ),
        border: UnderlineInputBorder(),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: Color(0xFFC62828),
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget urgencyChip(String title) {
    bool selected = selectedUrgency == title;

    return ChoiceChip(
      label: Text(title),
      selected: selected,
      showCheckmark: false,
      selectedColor: Color(0xFFF44336),
      backgroundColor: Colors.white,
      side: BorderSide(color: Color(0xFFF44336)),
      labelStyle: TextStyle(
        color: selected ? Colors.white : Color(0xFFC62828),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      onSelected: (value) {
        setState(() {
          selectedUrgency = title;
        });
      },
    );
  }

  Future<void> postRequest() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedBloodGroup == null || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select blood group and required date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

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

      List<geo.Location> locations =
      await geocoding.locationFromAddress(
        cityController.text.trim(),
      );

      if (locations.isEmpty) {
        throw Exception('Location not found. Please enter a valid address.');
      }

      double latitude = locations.first.latitude;
      double longitude = locations.first.longitude;

      final request = RequestBloodModel(
        userId: user.id,
        patientName: patientController.text.trim(),
        bloodGroup: selectedBloodGroup!,
        units: double.parse(unitsController.text.trim()),
        hospital: hospitalController.text.trim(),
        location: cityController.text.trim(),
        latitude: latitude,
        longitude: longitude,
        urgency: selectedUrgency,
        requiredDate: selectedDate!,
        note: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
      );

      await requestService.createRequest(request);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Blood request posted successfully - Pending'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => Home(),
        ),
      );

    } catch (e) {

      debugPrint('Request Blood Error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to post request: $e'),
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
    patientController.dispose();
    unitsController.dispose();
    hospitalController.dispose();
    cityController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Color(0xFFFFF5F5),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                "Request Details",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263238),
                ),
              ),

              SizedBox(height: 5),

              Text(
                "Enter the patient details to request blood.",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),

              SizedBox(height: 15),

              inputField(
                hint: 'Patient name',
                icon: Icons.person,
                controller: patientController,
              ),

              SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: selectedBloodGroup,
                decoration: InputDecoration(
                  hintText: 'Blood group',
                  prefixIcon: Icon(
                    Icons.bloodtype,
                    color: Colors.grey,
                    size: 20,
                  ),
                  border: UnderlineInputBorder(),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFFC62828),
                      width: 2,
                    ),
                  ),
                ),
                items: bloodGroups.map((group) {
                  return DropdownMenuItem(
                    value: group,
                    child: Text(group),
                  );
                }).toList(),
                validator: (value) {
                  if (value == null) {
                    return 'Please select blood group';
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() {
                    selectedBloodGroup = value;
                  });
                },
              ),

              SizedBox(height: 10),

              inputField(
                hint: 'Units needed',
                icon: Icons.water_drop,
                controller: unitsController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter units needed';
                  }

                  double? units = double.tryParse(value.trim());

                  if (units == null || units <= 0) {
                    return 'Enter a valid number of units';
                  }

                  return null;
                },
              ),

              SizedBox(height: 10),

              inputField(
                hint: 'Hospital name',
                icon: Icons.local_hospital,
                controller: hospitalController,
              ),

              SizedBox(height: 10),

              inputField(
                hint: 'City / Location',
                icon: Icons.location_on,
                controller: cityController,
              ),

              SizedBox(height: 20),

              Text(
                "Urgency",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              SizedBox(height: 7),

              Wrap(
                spacing: 8,
                children: [
                  urgencyChip('Normal'),
                  urgencyChip('Urgent'),
                  urgencyChip('Critical'),
                ],
              ),

              SizedBox(height: 15),

              Text(
                "Required Date",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              SizedBox(height: 5),

              InkWell(
                onTap: selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.calendar_today,
                      color: Colors.grey,
                      size: 20,
                    ),
                    border: UnderlineInputBorder(),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Color(0xFFC62828),
                      ),
                    ),
                  ),
                  child: Text(
                    selectedDate == null
                        ? 'Select required date'
                        : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                    style: TextStyle(
                      fontSize: 14,
                      color: selectedDate == null
                          ? Colors.grey
                          : Colors.black,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 15),

              TextFormField(
                controller: noteController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Note (optional)',
                  prefixIcon: Icon(
                    Icons.note_alt_outlined,
                    color: Colors.grey,
                    size: 20,
                  ),
                  border: UnderlineInputBorder(),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFFC62828),
                      width: 2,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 25),

              Center(
                child: SizedBox(
                  width: 200,
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFF44336),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),

                    onPressed: isLoading ? null : postRequest,

                    child: isLoading
                        ? SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : Text(
                      "Post Request",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 15),

            ],
          ),
        ),
      ),
    );
  }
}
