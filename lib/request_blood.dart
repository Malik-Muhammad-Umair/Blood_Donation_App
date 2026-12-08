
import 'package:flutter/material.dart';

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

  String? selectedBloodGroup;
  String selectedUrgency = 'Normal';
  DateTime? selectedDate;

  final List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  Future<void> selectDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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

  void postRequest() {
    if (_formKey.currentState!.validate()) {

      if (selectedBloodGroup == null || selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select blood group and required date'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Blood request posted successfully'),
          backgroundColor: Colors.green,
        ),
      );

      _formKey.currentState!.reset();

      patientController.clear();
      unitsController.clear();
      hospitalController.clear();
      cityController.clear();
      noteController.clear();

      setState(() {
        selectedBloodGroup = null;
        selectedUrgency = 'Normal';
        selectedDate = null;
      });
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

      appBar: AppBar(
        title: Text(
          "Request Blood",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Color(0xFFC62726), // Red background
        foregroundColor: Color(0xFF263238), // Dark blue-grey text/icon
        elevation: 0,
      ),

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
                  fontSize: 17,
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

                  int? units = int.tryParse(value);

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
                    onPressed: postRequest,
                    child: Text(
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
