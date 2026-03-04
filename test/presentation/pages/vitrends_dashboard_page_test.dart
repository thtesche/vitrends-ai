import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vitrends_ai/presentation/pages/vitrends_dashboard_page.dart';
import 'package:vitrends_ai/presentation/widgets/smart_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vitrends_ai/core/providers/heart_rate_provider.dart';

void main() {
  group('ViTrendsDashboardPage Tests', () {
    testWidgets('renders 4 SmartCards in a Grid', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});

      // Create a test GoRouter
      final testRouter = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const ViTrendsDashboardPage(),
          ),
          GoRoute(
            path: '/cardio',
            builder: (context, state) => const Scaffold(body: Text('Cardio')),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            heartRateProvider.overrideWith(
              (ref) => Future.value([60.0, 62.0, 61.0, 59.0, 60.0, 58.0]),
            ),
            heartRateInsightProvider.overrideWith(
              (ref) => Future.value('All good'),
            ),
          ],
          child: MaterialApp.router(routerConfig: testRouter),
        ),
      );

      // Wait for FutureProviders to complete
      await tester.pumpAndSettle();

      // Verify page titles and text are present
      expect(find.text('KI Food Scanner'), findsOneWidget);
      expect(find.text('Was isst du gerade?'), findsOneWidget);

      // Verify that 4 SmartCard widgets are rendered
      expect(find.byType(SmartCard), findsNWidgets(4));

      // Verify individual SmartCard titles
      expect(find.text('Ruhepuls'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('Sleep'), findsOneWidget);
      expect(find.text('Nutrition'), findsOneWidget);

      // Verify routing on card tap
      await tester.tap(find.text('Ruhepuls'));
      await tester.pumpAndSettle();

      // Check if navigated to Cardio placeholder
      expect(find.text('Cardio'), findsOneWidget);
    });
  });
}
