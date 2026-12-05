import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:aquamart/data/seed_catalog.dart';
import 'package:aquamart/models/product.dart';
import 'package:aquamart/providers/auth_provider.dart';
import 'package:aquamart/providers/cart_provider.dart';
import 'package:aquamart/providers/theme_provider.dart';
import 'package:aquamart/screens/auth/unified_auth_screen.dart';

void main() {
  test('SeedCatalog contains 50+ products across all 5 categories with wholesale pricing', () {
    expect(SeedCatalog.products.length, greaterThanOrEqualTo(50));

    for (final cat in ProductCategory.values) {
      expect(
        SeedCatalog.products.where((p) => p.category == cat),
        isNotEmpty,
      );
    }

    for (final p in SeedCatalog.products) {
      expect(p.wholesalePrice, lessThan(p.retailPrice));
      expect(p.retailPrice, lessThanOrEqualTo(p.mrp));
    }
  });

  test('CartProvider separates customer retail and dealer bulk carts', () {
    final cart = CartProvider();
    final purifier = SeedCatalog.products.first;

    cart.addItem(purifier, isDealer: false);
    cart.addItem(purifier, isDealer: true);

    expect(cart.itemCountFor(isDealer: false), 1);
    expect(cart.itemCountFor(isDealer: true), purifier.moq);
    expect(
      cart.subtotalFor(isDealer: true),
      purifier.wholesalePrice * purifier.moq,
    );
  });

  testWidgets('UnifiedAuthScreen renders unified login and customer/dealer registration toggle',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: const MaterialApp(home: UnifiedAuthScreen()),
      ),
    );

    expect(find.text('One Login for Customer & Dealer'), findsOneWidget);
    expect(find.text('Customer Demo'), findsOneWidget);
    expect(find.text('Dealer Demo'), findsOneWidget);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Dealer'), findsOneWidget);
  });
}
