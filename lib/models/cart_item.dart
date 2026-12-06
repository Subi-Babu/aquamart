import 'product.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
    required this.isDealerMode,
  });

  final Product product;
  final int quantity;
  final bool isDealerMode;

  double get unitPrice => isDealerMode
      ? product.wholesalePriceForQty(quantity)
      : product.retailPrice;

  double get lineTotal => unitPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
      isDealerMode: isDealerMode,
    );
  }

  Map<String, dynamic> toOrderItemMap() {
    return {
      'productId': product.id,
      'sku': product.sku,
      'name': product.name,
      'category': product.category.label,
      'imageAsset': product.imageAsset,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'lineTotal': lineTotal,
    };
  }
}
