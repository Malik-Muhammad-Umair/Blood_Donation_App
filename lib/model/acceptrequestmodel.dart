class AcceptRequestModel {
  String requestId;
  String donorId;
  String donorName;
  String donorPhone;
  String status;

  AcceptRequestModel({
    required this.requestId,
    required this.donorId,
    required this.donorName,
    required this.donorPhone,
    this.status = 'Accepted',
  });

  Map<String, dynamic> toMap() {
    return {
      'request_id': requestId,
      'donor_id': donorId,
      'donor_name': donorName,
      'donor_phone': donorPhone,
      'status': status,
    };
  }

  factory AcceptRequestModel.fromMap(Map<String, dynamic> map) {
    return AcceptRequestModel(
      requestId: map['request_id'].toString(),
      donorId: map['donor_id'] ?? '',
      donorName: map['donor_name'] ?? '',
      donorPhone: map['donor_phone'] ?? '',
      status: map['status'] ?? 'Accepted',
    );
  }
}