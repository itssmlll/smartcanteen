import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/auth_repository.dart';
import '../../features/admin/presentation/admin_shell_screens.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/cart/presentation/cart_sheet.dart';
import '../../features/discovery/presentation/explore_screen.dart';
import '../../features/home/presentation/customer_home_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/vendor/presentation/vendor_shell_screens.dart';
import '../../shared/widgets/role_nav_shells.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final sessionAsync = ref.watch(sessionProvider);

  return GoRouter(
    initialLocation: '/customer/home',
    redirect: (context, state) {
      if (sessionAsync.isLoading) return null;

      final profile = sessionAsync.valueOrNull;
      final loc = state.matchedLocation;
      final isLogin = loc == '/login';

      if (profile == null) {
        if (loc.startsWith('/vendor') || loc.startsWith('/admin')) {
          return '/login';
        }
        return null;
      }

      if (isLogin) {
        return switch (profile.role) {
          UserRole.customer => '/customer/home',
          UserRole.vendor => '/vendor/dashboard',
          UserRole.administrator => '/admin/overview',
        };
      }

      if (profile.role == UserRole.vendor && !loc.startsWith('/vendor')) {
        return '/vendor/dashboard';
      }
      if (profile.role == UserRole.administrator && !loc.startsWith('/admin')) {
        return '/admin/overview';
      }
      if (profile.role == UserRole.customer &&
          (loc.startsWith('/vendor') || loc.startsWith('/admin'))) {
        return '/customer/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const CartPlaceholderScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            CustomerNavShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/home',
                builder: (context, state) => const CustomerHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/explore',
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/orders',
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/favorites',
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            VendorNavShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vendor/dashboard',
                builder: (context, state) => const VendorDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vendor/orders',
                builder: (context, state) => const VendorOrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vendor/menu',
                builder: (context, state) => const VendorMenuScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vendor/reports',
                builder: (context, state) => const VendorReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vendor/profile',
                builder: (context, state) => const VendorProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AdminNavShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/overview',
                builder: (context, state) => const AdminOverviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/users',
                builder: (context, state) => const AdminUsersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/vendors',
                builder: (context, state) => const AdminVendorsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/canteens',
                builder: (context, state) => const AdminCanteensScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/transactions',
                builder: (context, state) => const AdminTransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/reports',
                builder: (context, state) => const AdminReportsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
