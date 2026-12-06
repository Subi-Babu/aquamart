class OrderItemSummary {
  const OrderItemSummary({
    required this.productId,
    required this.sku,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.imageAsset = 'assets/products/purifier_ro_wall.jpg',
  });

  final String productId;
  final String sku;
  final String name;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
  final String imageAsset;

  factory OrderItemSummary.fromMap(Map<String, dynamic> map) {
    return OrderItemSummary(
      productId: map['productId'] as String? ?? '',
      sku: map['sku'] as String? ?? '',
      name: map['name'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
      lineTotal: (map['lineTotal'] as num?)?.toDouble() ?? 0,
      imageAsset:
          map['imageAsset'] as String? ?? 'assets/products/purifier_ro_wall.jpg',
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.orderType,
    required this.status,
    required this.totalAmount,
    required this.paymentId,
    required this.paymentMethod,
    required this.deliveryAddress,
    required this.latitude,
    required this.longitude,
    required this.items,
    required this.createdAt,
    this.businessName,
    this.notes,
  });

  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String userPhone;
  final String orderType; // 'customer' | 'dealer_bulk'
  final String status; // 'Placed' | 'Confirmed' | 'Dispatched' | 'Delivered'
  final double totalAmount;
  final String paymentId;
  final String paymentMethod;
  final String deliveryAddress;
  final double latitude;
  final double longitude;
  final List<OrderItemSummary> items;
  final DateTime createdAt;
  final String? businessName;
  final String? notes;

  bool get isDealerOrder => orderType == 'dealer_bulk';

  int get totalUnits =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    final rawItems = map['items'] as List<dynamic>? ?? const [];
    return OrderModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      userEmail: map['userEmail'] as String? ?? '',
      userPhone: map['userPhone'] as String? ?? '',
      orderType: map['orderType'] as String? ?? 'customer',
      status: map['status'] as String? ?? 'Placed',
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0,
      paymentId: map['paymentId'] as String? ?? '',
      paymentMethod: map['paymentMethod'] as String? ?? 'Razorpay Test',
      deliveryAddress: map['deliveryAddress'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      items: rawItems
          .map((e) => OrderItemSummary.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      businessName: map['businessName'] as String?,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userPhone': userPhone,
      'orderType': orderType,
      'status': status,
      'totalAmount': totalAmount,
      'paymentId': paymentId,
      'paymentMethod': paymentMethod,
      'deliveryAddress': deliveryAddress,
      'latitude': latitude,
      'longitude': longitude,
      'items': items
          .map((e) => {
                'productId': e.productId,
                'sku': e.sku,
                'name': e.name,
                'quantity': e.quantity,
                'unitPrice': e.unitPrice,
                'lineTotal': e.lineTotal,
                'imageAsset': e.imageAsset,
              })
          .toList(),
      'createdAt': createdAt.toIso8601String(),
      if (businessName != null) 'businessName': businessName,
      if (notes != null) 'notes': notes,
    };
  }
}
