
class RequestBloodModel {
  String userId;
  String patientName;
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

  // Model to Map
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'patient_name': patientName,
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

  // Map to Model
  factory RequestBloodModel.fromMap(Map<String, dynamic> map) {
    return RequestBloodModel(
      userId: map['user_id'] as String,
      patientName: map['patient_name'] as String,
      bloodGroup: map['blood_group'] as String,
      units: (map['units'] as num).toDouble(),
      hospital: map['hospital'] as String,
      location: map['location'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      urgency: map['urgency'] as String?,
      requiredDate: DateTime.parse(map['required_date'] as String),
      note: map['note'] as String?,
      status: map['status'] as String? ?? 'Pending',
    );
  }
}
