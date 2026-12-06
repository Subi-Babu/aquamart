class ServiceBooking {
  const ServiceBooking({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.serviceType,
    required this.purifierModel,
    required this.preferredDate,
    required this.preferredSlot,
    required this.address,
    required this.issueNotes,
    required this.status,
    required this.createdAt,
    this.technicianName,
  });

  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String serviceType; // Installation, Filter Change, AMC Plan, Repair
  final String purifierModel;
  final String preferredDate;
  final String preferredSlot;
  final String address;
  final String issueNotes;
  final String status; // Requested, Assigned, Completed, Cancelled
  final DateTime createdAt;
  final String? technicianName;

  factory ServiceBooking.fromMap(String id, Map<String, dynamic> map) {
    return ServiceBooking(
      id: id,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      userPhone: map['userPhone'] as String? ?? '',
      serviceType: map['serviceType'] as String? ?? 'Installation',
      purifierModel: map['purifierModel'] as String? ?? '',
      preferredDate: map['preferredDate'] as String? ?? '',
      preferredSlot: map['preferredSlot'] as String? ?? '10:00 AM - 1:00 PM',
      address: map['address'] as String? ?? '',
      issueNotes: map['issueNotes'] as String? ?? '',
      status: map['status'] as String? ?? 'Requested',
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      technicianName: map['technicianName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'serviceType': serviceType,
      'purifierModel': purifierModel,
      'preferredDate': preferredDate,
      'preferredSlot': preferredSlot,
      'address': address,
      'issueNotes': issueNotes,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      if (technicianName != null) 'technicianName': technicianName,
    };
  }
}
