
class CompleteProfileModel {
  String userId;
  String bloodGroup;
  String phone;
  String location;
  double latitude;
  double longitude;
  String dob;
  String? lastDonation;

  CompleteProfileModel({
    required this.userId,
    required this.bloodGroup,
    required this.phone,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.dob,
    this.lastDonation,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'blood_group': bloodGroup,
      'phone': phone,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'dob': dob,
      'last_donation': lastDonation,
    };
  }

  factory CompleteProfileModel.fromMap(Map<String, dynamic> map) {
    return CompleteProfileModel(
      userId: map['user_id'] as String,
      bloodGroup: map['blood_group'] as String,
      phone: map['phone'] as String,
      location: map['location'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      dob: map['dob'] as String,
      lastDonation: map['last_donation'] as String?,
    );
  }
}
