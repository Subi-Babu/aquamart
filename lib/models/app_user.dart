enum UserRole { customer, dealer, admin }

enum DealerStatus { pending, approved, rejected }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
    this.dealerStatus = DealerStatus.approved,
    this.businessName,
    this.gstNumber,
    this.city,
    this.referralCode = '',
    this.referralCredits = 0,
    this.fcmToken,
    this.createdAt,
  });

  final String uid;
  final String email;
  final String name;
  final String phone;
  final UserRole role;
  final DealerStatus dealerStatus;
  final String? businessName;
  final String? gstNumber;
  final String? city;
  final String referralCode;
  final double referralCredits;
  final String? fcmToken;
  final DateTime? createdAt;

  bool get isDealer => role == UserRole.dealer;
  bool get isApprovedDealer =>
      role == UserRole.dealer && dealerStatus == DealerStatus.approved;

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    final roleStr = (map['role'] as String? ?? 'customer').toLowerCase();
    final statusStr =
        (map['dealerStatus'] as String? ?? 'approved').toLowerCase();

    return AppUser(
      uid: uid,
      email: map['email'] as String? ?? '',
      name: map['name'] as String? ?? 'AquaMart User',
      phone: map['phone'] as String? ?? '',
      role: switch (roleStr) {
        'dealer' => UserRole.dealer,
        'admin' => UserRole.admin,
        _ => UserRole.customer,
      },
      dealerStatus: switch (statusStr) {
        'pending' => DealerStatus.pending,
        'rejected' => DealerStatus.rejected,
        _ => DealerStatus.approved,
      },
      businessName: map['businessName'] as String?,
      gstNumber: map['gstNumber'] as String?,
      city: map['city'] as String?,
      referralCode: map['referralCode'] as String? ??
          'AQUA-${uid.substring(0, uid.length >= 5 ? 5 : uid.length).toUpperCase()}',
      referralCredits: (map['referralCredits'] as num?)?.toDouble() ?? 500,
      fcmToken: map['fcmToken'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phone': phone,
      'role': role.name,
      'dealerStatus': dealerStatus.name,
      if (businessName != null) 'businessName': businessName,
      if (gstNumber != null) 'gstNumber': gstNumber,
      if (city != null) 'city': city,
      'referralCode': referralCode,
      'referralCredits': referralCredits,
      if (fcmToken != null) 'fcmToken': fcmToken,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  AppUser copyWith({
    UserRole? role,
    DealerStatus? dealerStatus,
    String? businessName,
    String? gstNumber,
    String? city,
    double? referralCredits,
    String? fcmToken,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      name: name,
      phone: phone,
      role: role ?? this.role,
      dealerStatus: dealerStatus ?? this.dealerStatus,
      businessName: businessName ?? this.businessName,
      gstNumber: gstNumber ?? this.gstNumber,
      city: city ?? this.city,
      referralCode: referralCode,
      referralCredits: referralCredits ?? this.referralCredits,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt,
    );
  }
}
