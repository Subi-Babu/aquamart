import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/aquamart_logo.dart';
import '../../providers/cart_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/notification_service.dart';
import '../customer/order_history_screen.dart';
import '../customer/profile_screen.dart';
import 'dealer_bulk_cart_screen.dart';
import 'dealer_catalog_screen.dart';

class DealerShell extends StatefulWidget {
  const DealerShell({super.key});

  @override
  State<DealerShell> createState() => _DealerShellState();
}

class _DealerShellState extends State<DealerShell> {
  int _index = 0;

  void _openTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final bulkUnits =
        context.watch<CartProvider>().itemCountFor(isDealer: true);
    final themeProv = context.watch<ThemeProvider>();

    final screens = [
      DealerCatalogScreen(onOpenBulkCart: () => _openTab(1)),
      const DealerBulkCartScreen(),
      const OrderHistoryScreen(isDealer: true),
      const ProfileScreen(isDealer: true),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const AquaMartBrandMark(
          height: 34,
          showRoleBadge: 'DEALER B2B',
          isDealer: true,
        ),
        actions: [
          ValueListenableBuilder(
            valueListenable: NotificationService.instance.notifications,
            builder: (context, list, _) {
              return IconButton(
                tooltip: 'Alerts',
                onPressed: () => _openTab(3),
                icon: Badge(
                  isLabelVisible: list.isNotEmpty,
                  label: Text('${list.length}'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Dark Mode',
            onPressed: themeProv.toggleTheme,
            icon: Icon(
              themeProv.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: IndexedStack(
          key: ValueKey(_index),
          index: _index,
          children: screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _openTab,
        indicatorColor: AppColors.dealerEmerald.withValues(alpha: 0.18),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2, color: AppColors.dealerEmerald),
            label: 'Wholesale',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: bulkUnits > 0,
              label: Text('$bulkUnits'),
              child: const Icon(Icons.local_shipping_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: bulkUnits > 0,
              label: Text('$bulkUnits'),
              child: const Icon(
                Icons.local_shipping,
                color: AppColors.dealerEmerald,
              ),
            ),
            label: 'Bulk Order',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon:
                Icon(Icons.receipt_long, color: AppColors.dealerEmerald),
            label: 'History',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon:
                Icon(Icons.storefront, color: AppColors.dealerEmerald),
            label: 'Dealer Hub',
          ),
        ],
      ),
    );
  }
}
