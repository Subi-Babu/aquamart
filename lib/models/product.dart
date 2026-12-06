enum ProductCategory {
  purifiers('Purifiers'),
  dispensers('Dispensers'),
  pumps('Pumps'),
  filters('Filters'),
  spares('Spares');

  const ProductCategory(this.label);
  final String label;

  static ProductCategory fromLabel(String value) {
    final lower = value.toLowerCase();
    return ProductCategory.values.firstWhere(
      (c) => c.label.toLowerCase() == lower || c.name.toLowerCase() == lower,
      orElse: () => ProductCategory.purifiers,
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.description,
    required this.imageAsset,
    required this.mrp,
    required this.retailPrice,
    required this.wholesalePrice,
    required this.moq,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.specs,
    this.isFeatured = false,
  });

  final String id;
  final String sku;
  final String name;
  final ProductCategory category;
  final String description;
  final String imageAsset;
  final double mrp;
  final double retailPrice;
  final double wholesalePrice;
  final int moq;
  final double rating;
  final int reviewCount;
  final int stock;
  final List<String> specs;
  final bool isFeatured;

  int get customerDiscountPercent =>
      mrp > 0 ? (((mrp - retailPrice) / mrp) * 100).round() : 0;

  int get dealerMarginPercent => retailPrice > 0
      ? (((retailPrice - wholesalePrice) / retailPrice) * 100).round()
      : 0;

  /// Extra 5% discount when dealer orders >= 2x MOQ, 10% at >= 4x MOQ.
  double wholesalePriceForQty(int qty) {
    if (qty >= moq * 4) return (wholesalePrice * 0.90).roundToDouble();
    if (qty >= moq * 2) return (wholesalePrice * 0.95).roundToDouble();
    return wholesalePrice;
  }

  factory Product.fromMap(String id, Map<String, dynamic> map) {
    return Product(
      id: id,
      sku: map['sku'] as String? ?? id.toUpperCase(),
      name: map['name'] as String? ?? '',
      category: ProductCategory.fromLabel(map['category'] as String? ?? ''),
      description: map['description'] as String? ?? '',
      imageAsset: map['imageAsset'] as String? ??
          'assets/products/purifier_ro_wall.jpg',
      mrp: (map['mrp'] as num?)?.toDouble() ?? 0,
      retailPrice: (map['retailPrice'] as num?)?.toDouble() ?? 0,
      wholesalePrice: (map['wholesalePrice'] as num?)?.toDouble() ?? 0,
      moq: (map['moq'] as num?)?.toInt() ?? 5,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.6,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 42,
      stock: (map['stock'] as num?)?.toInt() ?? 50,
      specs: (map['specs'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isFeatured: map['isFeatured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sku': sku,
      'name': name,
      'category': category.label,
      'description': description,
      'imageAsset': imageAsset,
      'mrp': mrp,
      'retailPrice': retailPrice,
      'wholesalePrice': wholesalePrice,
      'moq': moq,
      'rating': rating,
      'reviewCount': reviewCount,
      'stock': stock,
      'specs': specs,
      'isFeatured': isFeatured,
    };
  }
}
