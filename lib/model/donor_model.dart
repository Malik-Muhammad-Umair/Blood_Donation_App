
class Donor {
  String userId;
  String name;
  String bloodGroup;
  String phone;
  String city;
  double distance;
  bool available;
  bool requested;

  Donor({
    required this.userId,
    required this.name,
    required this.bloodGroup,
    required this.phone,
    required this.city,
    required this.distance,
    required this.available,
    this.requested = false,
  });

  // CONVERT MAP TO DONOR MODEL
  factory Donor.fromMap(Map<String, dynamic> map) {
    return Donor(
      userId: map['user_id']?.toString() ?? '',
      name: map['full_name'] ?? 'Blood Donor',
      bloodGroup: map['blood_group'] ?? '',
      phone: map['phone'] ?? '',
      city: map['location'] ?? 'Unknown',
      distance: (map['distance'] as num?)?.toDouble() ?? 0.0,
      available: map['available'] ?? true,
    );
  }
}
