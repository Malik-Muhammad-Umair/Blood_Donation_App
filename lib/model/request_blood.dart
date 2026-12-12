class RequestBloodModel {
  String userId;
  String patientName;
  String phone;
  String bloodGroup;
  double units;
  String hospital;
  String location;
  double latitude;
  double longitude;
  String? urgency;
  DateTime requiredDate;
  String? note;
  String status;

  RequestBloodModel({
    required this.userId,
    required this.patientName,
    required this.phone,
    required this.bloodGroup,
    required this.units,
    required this.hospital,
    required this.location,
    required this.latitude,
    required this.longitude,
    this.urgency,
    required this.requiredDate,
    this.note,
    this.status = 'Pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'patient_name': patientName,
      'phone': phone,
      'blood_group': bloodGroup,
      'units': units,
      'hospital': hospital,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'urgency': urgency,
      'required_date': requiredDate.toIso8601String(),
      'note': note,
      'status': status,
    };
  }

  factory RequestBloodModel.fromMap(Map<String, dynamic> map) {
    return RequestBloodModel(
      userId: map['user_id']?.toString() ?? '',
      patientName: map['patient_name']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      bloodGroup: map['blood_group']?.toString() ?? '',
      units: double.tryParse(map['units'].toString()) ?? 0.0,
      hospital: map['hospital']?.toString() ?? '',
      location: map['location']?.toString() ?? '',
      latitude: double.tryParse(map['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(map['longitude'].toString()) ?? 0.0,
      urgency: map['urgency']?.toString(),
      requiredDate: DateTime.tryParse(
        map['required_date']?.toString() ?? '',
      ) ??
          DateTime.now(),
      note: map['note']?.toString(),
      status: map['status']?.toString() ?? 'Pending',
    );
  }
}