import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/order_model.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  bool _placing = false;
  StreamSubscription<List<OrderModel>>? _sub;
  String? _boundUid;

  List<OrderModel> get orders => _orders;
  bool get isPlacing => _placing;

  List<OrderModel> get customerOrders =>
      _orders.where((o) => !o.isDealerOrder).toList();

  List<OrderModel> get dealerOrders =>
      _orders.where((o) => o.isDealerOrder).toList();

  void bindUser(String? uid) {
    if (_boundUid == uid) return;
    _boundUid = uid;
    _sub?.cancel();
    if (uid == null) {
      _orders = [];
      notifyListeners();
      return;
    }

    _sub = FirebaseService.instance.watchUserOrders(uid).listen(
      (list) {
        _orders = list;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  Future<OrderModel> submitOrder({
    required AppUser user,
    required List<CartItem> items,
    required double totalAmount,
    required String paymentId,
    required String paymentMethod,
    required String deliveryAddress,
    required double latitude,
    required double longitude,
    required bool isDealerOrder,
    String? notes,
  }) async {
    _placing = true;
    notifyListeners();

    final orderId =
        'AQM-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    final order = OrderModel(
      id: orderId,
      userId: user.uid,
      userName: user.name,
      userEmail: user.email,
      userPhone: user.phone,
      orderType: isDealerOrder ? 'dealer_bulk' : 'customer',
      status: 'Placed',
      totalAmount: totalAmount,
      paymentId: paymentId,
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
      latitude: latitude,
      longitude: longitude,
      businessName: user.businessName,
      notes: notes,
      items: items
          .map(
            (e) => OrderItemSummary(
              productId: e.product.id,
              sku: e.product.sku,
              name: e.product.name,
              quantity: e.quantity,
              unitPrice: e.unitPrice,
              lineTotal: e.lineTotal,
              imageAsset: e.product.imageAsset,
            ),
          )
          .toList(),
      createdAt: DateTime.now(),
    );

    try {
      await FirebaseService.instance.placeOrder(order);
    } catch (e) {
      debugPrint('Order Firestore write fallback: $e');
      _orders = [order, ..._orders];
    }

    await NotificationService.instance.sendOrderAlerts(
      orderId: order.id,
      customerName: user.businessName ?? user.name,
      email: user.email,
      phone: user.phone,
      totalAmount: order.totalAmount,
      orderType: order.orderType,
    );

    _placing = false;
    notifyListeners();
    return order;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
