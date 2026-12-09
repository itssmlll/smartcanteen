import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/cyber_colors.dart';
import '../../features/canteen/state/canteen_store.dart';

class CustomerNavShell extends ConsumerWidget {
  const CustomerNavShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(canteenStoreProvider).totalCartCount;

    return Scaffold(
      body: navigationShell,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: CyberColors.cyberRed,
        foregroundColor: CyberColors.primaryText,
        onPressed: () => context.push('/cart'),
        icon: const Icon(Icons.shopping_bag_outlined),
        label: Text('KERANJANG ($cartCount)'),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: CyberColors.secondaryBlack,
        indicatorColor: CyberColors.cyberRed.withValues(alpha: 0.25),
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.blur_on_outlined),
            selectedIcon: Icon(Icons.blur_on, color: CyberColors.cyberRed),
            label: 'HOME',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: CyberColors.cyberRed),
            label: 'EXPLORE',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: CyberColors.cyberRed),
            label: 'ORDERS',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: CyberColors.cyberRed),
            label: 'FAVORITES',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: CyberColors.cyberRed),
            label: 'PROFILE',
          ),
        ],
      ),
    );
  }
}

class VendorNavShell extends StatelessWidget {
  const VendorNavShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: CyberColors.secondaryBlack,
        indicatorColor: CyberColors.electricCyan.withValues(alpha: 0.2),
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Profil'),
        ],
      ),
    );
  }
}

class AdminNavShell extends StatelessWidget {
  const AdminNavShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: CyberColors.secondaryBlack,
        indicatorColor: CyberColors.cyberPurple.withValues(alpha: 0.25),
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.hub_outlined),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            label: 'Vendors',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_mall_directory_outlined),
            label: 'Kantin',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
