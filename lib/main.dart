import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config/environment.dart';
import 'core/theme/app_theme.dart';
import 'core/error/error_handler.dart';
import 'core/network/auth_interceptor.dart';
import 'core/auth/auth_guard.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/providers/auth_provider.dart';

import 'features/navigation/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Set environment based on build mode
  Environment environment = Environment.development;

  // Detect environment from build mode or environment variable
  const String envString = String.fromEnvironment('FLUTTER_ENV');
  if (envString.isNotEmpty) {
    switch (envString.toLowerCase()) {
      case 'staging':
        environment = Environment.staging;
        break;
      case 'production':
        environment = Environment.production;
        break;
      default:
        environment = Environment.development;
    }
  } else {
    // Use build mode as fallback
    assert(() {
      environment = Environment.development;
      return true;
    }());

    // In release mode, default to production unless specified
    if (const bool.fromEnvironment('dart.vm.product')) {
      environment = Environment.production;
    }
  }

  EnvironmentConfig.setEnvironment(environment);

  // Initialize error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    ErrorHandler.handleError(
      details.exception,
      details.stack,
      context: 'Flutter Error',
    );
  };

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );

  // Set global provider container for auth interceptor
  globalProviderContainer = container;

  runApp(UncontrolledProviderScope(
    container: container,
    child: const RidersApp(),
  ));
}

class RidersApp extends ConsumerWidget {
  const RidersApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the auth state to rebuild the entire app when it changes
    final authState = ref.watch(authNotifierProvider);

    return MaterialApp(
      title: EnvironmentConfig.appName,
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
      home: authState.when(
        data: (rider) {
          if (rider != null) {
            return const ProtectedRoute(child: MainNavigationScreen());
          } else {
            return const PublicRoute(child: LoginScreen());
          }
        },
        loading: () {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Initializing app...'),
                ],
              ),
            ),
          );
        },
        error: (error, stack) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: $error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Try to re-initialize auth
                      ref.invalidate(authNotifierProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(60),
                ),
                child: Icon(
                  Icons.delivery_dining,
                  size: 60,
                  color: Colors.blue.shade600,
                ),
              ),

              const SizedBox(height: 48),

              // Welcome Text
              Text(
                'Welcome to Riders App',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              Text(
                'Manage your deliveries efficiently with our comprehensive rider app',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              // Features List
              _buildFeatureItem(
                context,
                icon: Icons.assignment,
                title: 'Manage Deliveries',
                subtitle: 'View and track all your assigned orders',
              ),

              const SizedBox(height: 16),

              _buildFeatureItem(
                context,
                icon: Icons.location_on,
                title: 'Real-time Tracking',
                subtitle: 'Track your location and delivery progress',
              ),

              const SizedBox(height: 16),

              _buildFeatureItem(
                context,
                icon: Icons.edit,
                title: 'Digital Signatures',
                subtitle: 'Capture client signatures digitally',
              ),

              const SizedBox(height: 16),

              _buildFeatureItem(
                context,
                icon: Icons.history,
                title: 'Delivery History',
                subtitle: 'Access complete delivery records',
              ),

              const Spacer(),

              // Get Started Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to login screen
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.blue.shade600, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
