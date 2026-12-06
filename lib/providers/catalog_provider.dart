import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/seed_catalog.dart';
import '../models/product.dart';
import '../services/firebase_service.dart';

enum CatalogSort { featured, priceLowHigh, priceHighLow, rating }

class CatalogProvider extends ChangeNotifier {
  List<Product> _allProducts = List<Product>.from(SeedCatalog.products);
  ProductCategory? _selectedCategory;
  String _searchQuery = '';
  CatalogSort _sort = CatalogSort.featured;
  StreamSubscription<List<Product>>? _sub;

  List<Product> get allProducts => _allProducts;
  ProductCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  CatalogSort get sort => _sort;

  void init() {
    _sub?.cancel();
    _sub = FirebaseService.instance.watchProducts().listen(
      (items) {
        if (items.isNotEmpty) {
          _allProducts = items;
          notifyListeners();
        }
      },
      onError: (_) {},
    );
  }

  void setCategory(ProductCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSort(CatalogSort sort) {
    _sort = sort;
    notifyListeners();
  }

  List<Product> get featuredProducts =>
      _allProducts.where((p) => p.isFeatured).toList();

  List<Product> get filteredProducts {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = _allProducts.where((p) {
      final matchesCat =
          _selectedCategory == null || p.category == _selectedCategory;
      final matchesSearch = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          p.category.label.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();

    switch (_sort) {
      case CatalogSort.priceLowHigh:
        filtered.sort((a, b) => a.retailPrice.compareTo(b.retailPrice));
      case CatalogSort.priceHighLow:
        filtered.sort((a, b) => b.retailPrice.compareTo(a.retailPrice));
      case CatalogSort.rating:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      case CatalogSort.featured:
        filtered.sort((a, b) {
          if (a.isFeatured == b.isFeatured) return 0;
          return a.isFeatured ? -1 : 1;
        });
    }
    return filtered;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
