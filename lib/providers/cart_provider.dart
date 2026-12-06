import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _customerItems = {};
  final Map<String, CartItem> _dealerItems = {};

  List<CartItem> itemsFor({required bool isDealer}) =>
      (isDealer ? _dealerItems : _customerItems).values.toList();

  int itemCountFor({required bool isDealer}) =>
      itemsFor(isDealer: isDealer).fold(0, (sum, e) => sum + e.quantity);

  double subtotalFor({required bool isDealer}) =>
      itemsFor(isDealer: isDealer).fold(0, (sum, e) => sum + e.lineTotal);

  double gstFor({required bool isDealer}) =>
      isDealer ? (subtotalFor(isDealer: true) * 0.18).roundToDouble() : 0;

  double grandTotalFor({required bool isDealer}) =>
      subtotalFor(isDealer: isDealer) + gstFor(isDealer: isDealer);

  int quantityOf(String productId, {required bool isDealer}) =>
      (isDealer ? _dealerItems : _customerItems)[productId]?.quantity ?? 0;

  void addItem(Product product, {required bool isDealer, int? quantity}) {
    final map = isDealer ? _dealerItems : _customerItems;
    final stepQty = quantity ?? (isDealer ? product.moq : 1);
    final existing = map[product.id];
    if (existing != null) {
      map[product.id] = existing.copyWith(quantity: existing.quantity + stepQty);
    } else {
      map[product.id] = CartItem(
        product: product,
        quantity: stepQty,
        isDealerMode: isDealer,
      );
    }
    notifyListeners();
  }

  void updateQuantity(String productId, int newQty, {required bool isDealer}) {
    final map = isDealer ? _dealerItems : _customerItems;
    final existing = map[productId];
    if (existing == null) return;

    final minQty = isDealer ? existing.product.moq : 1;
    if (newQty < minQty) {
      map.remove(productId);
    } else {
      map[productId] = existing.copyWith(quantity: newQty);
    }
    notifyListeners();
  }

  void removeItem(String productId, {required bool isDealer}) {
    final map = isDealer ? _dealerItems : _customerItems;
    map.remove(productId);
    notifyListeners();
  }

  void clear({required bool isDealer}) {
    (isDealer ? _dealerItems : _customerItems).clear();
    notifyListeners();
  }
}
