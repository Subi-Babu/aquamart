import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/aquamart_logo.dart';
import '../../providers/cart_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/notification_service.dart';
import 'cart_checkout_screen.dart';
import 'customer_home_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';
import 'service_booking_screen.dart';

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _index = 0;

  void _openTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final cartCount =
        context.watch<CartProvider>().itemCountFor(isDealer: false);
    final themeProv = context.watch<ThemeProvider>();

    final screens = [
      CustomerHomeScreen(onOpenCart: () => _openTab(1)),
      const CartCheckoutScreen(),
      const ServiceBookingScreen(),
      const OrderHistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const AquaMartBrandMark(
          height: 34,
          showRoleBadge: 'CUSTOMER',
        ),
        actions: [
          ValueListenableBuilder(
            valueListenable: NotificationService.instance.notifications,
            builder: (context, list, _) {
              return IconButton(
                tooltip: 'Notifications',
                onPressed: () => _openTab(4),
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
        indicatorColor: AppColors.vibrantCyan.withValues(alpha: 0.18),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store, color: AppColors.deepOcean),
            label: 'Catalog',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart, color: AppColors.deepOcean),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.build_circle_outlined),
            selectedIcon: Icon(Icons.build_circle, color: AppColors.deepOcean),
            label: 'Service',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: AppColors.deepOcean),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.deepOcean),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
