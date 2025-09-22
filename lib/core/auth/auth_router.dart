import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/navigation/main_navigation_screen.dart';
import '../../features/orders/screens/order_details_screen.dart';
import '../../features/orders/screens/delivery_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import 'auth_guard.dart';

/// Authentication-aware router that handles protected and public routes
class AuthRouter {
  static const String loginRoute = '/login';
  static const String homeRoute = '/home';
  static const String ordersRoute = '/orders';
  static const String orderDetailsRoute = '/orders/:id';
  static const String deliveryRoute = '/delivery/:id';
  static const String profileRoute = '/profile';

  /// Generate routes with proper authentication guards
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case loginRoute:
        return MaterialPageRoute(
          builder: (context) => const PublicRoute(
            child: LoginScreen(),
          ),
          settings: settings,
        );

      case homeRoute:
        return MaterialPageRoute(
          builder: (context) => const ProtectedRoute(
            child: MainNavigationScreen(),
          ),
          settings: settings,
        );

      case orderDetailsRoute:
        final orderId = _extractOrderId(settings.name);
        if (orderId != null) {
          return MaterialPageRoute(
            builder: (context) => ProtectedRoute(
              child: OrderDetailsScreen(orderId: orderId),
            ),
            settings: settings,
          );
        }
        return _errorRoute(settings);

      case deliveryRoute:
        final orderId = _extractOrderId(settings.name);
        if (orderId != null) {
          return MaterialPageRoute(
            builder: (context) => ProtectedRoute(
              child: DeliveryScreen(orderId: orderId),
            ),
            settings: settings,
          );
        }
        return _errorRoute(settings);

      case profileRoute:
        return MaterialPageRoute(
          builder: (context) => const ProtectedRoute(
            child: ProfileScreen(),
          ),
          settings: settings,
        );

      default:
        return _errorRoute(settings);
    }
  }

  /// Extract order ID from route path
  static String? _extractOrderId(String? routeName) {
    if (routeName == null) return null;

    final regex = RegExp(r'/(?:orders|delivery)/(\d+)');
    final match = regex.firstMatch(routeName);
    return match?.group(1);
  }

  /// Error route for unknown paths
  static Route<dynamic> _errorRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(
          child: Text('Route not found'),
        ),
      ),
      settings: settings,
    );
  }

  /// Navigate to login screen
  static void navigateToLogin(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      loginRoute,
      (route) => false,
    );
  }

  /// Navigate to home screen
  static void navigateToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      homeRoute,
      (route) => false,
    );
  }

  /// Navigate to order details
  static void navigateToOrderDetails(BuildContext context, String orderId) {
    Navigator.pushNamed(context, '/orders/$orderId');
  }

  /// Navigate to delivery screen
  static void navigateToDelivery(BuildContext context, String orderId) {
    Navigator.pushNamed(context, '/delivery/$orderId');
  }
}

/// Consumer widget that provides authentication-aware navigation
class AuthRouterDelegate extends ConsumerWidget {
  final Widget child;

  const AuthRouterDelegate({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen for auth state changes and navigate accordingly
    ref.listen<AsyncValue<dynamic>>(authNotifierProvider, (previous, next) {
      next.whenData((rider) {
        if (rider == null &&
            ModalRoute.of(context)?.settings.name != AuthRouter.loginRoute) {
          // User logged out, navigate to login
          AuthRouter.navigateToLogin(context);
        } else if (rider != null &&
            ModalRoute.of(context)?.settings.name == AuthRouter.loginRoute) {
          // User logged in, navigate to home
          AuthRouter.navigateToHome(context);
        }
      });
    });

    return child;
  }
}
