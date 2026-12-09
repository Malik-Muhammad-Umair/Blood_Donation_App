
class CompleteProfileModel {
  String userId;
  String bloodGroup;
  String phone;
  double latitude;
  double longitude;
  String dob;
  String? lastDonation;

  CompleteProfileModel({
    required this.userId,
    required this.bloodGroup,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.dob,
    this.lastDonation,
  });

  // Model to Map
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'blood_group': bloodGroup,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
      'dob': dob,
      'last_donation': lastDonation,
    };
  }

  // Map to Model
  factory CompleteProfileModel.fromMap(Map<String, dynamic> map) {
    return CompleteProfileModel(
      userId: map['user_id'] as String,
      bloodGroup: map['blood_group'] as String,
      phone: map['phone'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      dob: map['dob'] as String,
      lastDonation: map['last_donation'] as String?,
    );
  }
}
