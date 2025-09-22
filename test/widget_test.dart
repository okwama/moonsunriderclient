// Riders App Widget Tests
//
// Tests for the Riders delivery app components.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riders_app/core/config/environment.dart';
import 'package:riders_app/core/theme/app_theme.dart';
import 'package:riders_app/core/theme/app_colors.dart';

void main() {
  group('Riders App Tests', () {
    setUpAll(() {
      // Initialize environment for tests
      EnvironmentConfig.setEnvironment(Environment.development);
    });

    testWidgets('App theme is properly configured',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: Center(
              child: Text('Test'),
            ),
          ),
        ),
      );

      // Verify the widget tree builds without errors
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('Environment configuration works', (WidgetTester tester) async {
      // Test environment configuration
      expect(EnvironmentConfig.environment, Environment.development);
      expect(EnvironmentConfig.isDevelopment, true);
      expect(EnvironmentConfig.isProduction, false);
      expect(EnvironmentConfig.enableLogging, true);
    });

    testWidgets('App colors are defined', (WidgetTester tester) async {
      // Test that app colors are properly defined
      expect(AppColors.primary, isA<Color>());
      expect(AppColors.secondary, isA<Color>());
      expect(AppColors.success, isA<Color>());
      expect(AppColors.warning, isA<Color>());
      expect(AppColors.error, isA<Color>());
    });

    testWidgets('Basic form widgets render correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Form(
              child: Column(
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Test Field'),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text('Test Button'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Verify form components render
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text('Test Field'), findsOneWidget);
      expect(find.text('Test Button'), findsOneWidget);
    });

    test('Environment base URL configuration', () {
      // Test different environment configurations
      EnvironmentConfig.setEnvironment(Environment.development);
      expect(EnvironmentConfig.baseUrl, contains('http://'));
      expect(EnvironmentConfig.enableLogging, true);

      EnvironmentConfig.setEnvironment(Environment.production);
      expect(EnvironmentConfig.baseUrl, contains('https://'));
      expect(EnvironmentConfig.enableLogging, false);

      // Reset to development for other tests
      EnvironmentConfig.setEnvironment(Environment.development);
    });
  });
}
