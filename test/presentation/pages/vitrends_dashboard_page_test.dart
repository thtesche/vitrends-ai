import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vitrends_ai/presentation/pages/vitrends_dashboard_page.dart';
import 'package:vitrends_ai/presentation/widgets/smart_card.dart';

void main() {
  group('ViTrendsDashboardPage Tests', () {
    testWidgets('renders 4 SmartCards in a Grid', (WidgetTester tester) async {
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
          child: MaterialApp.router(
            routerConfig: testRouter,
          ),
        ),
      );

      // Verify page titles and text are present
      expect(find.text('Hallo, Thomas! 👋'), findsOneWidget);
      expect(find.text('Dein persönlicher KI-Gesundheits­interpreter'), findsOneWidget);
      expect(find.text('Gemini Insights'), findsOneWidget);

      // Verify that 4 SmartCard widgets are rendered
      expect(find.byType(SmartCard), findsNWidgets(4));

      // Verify individual SmartCard titles
      expect(find.text('Cardiovascular'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('Sleep'), findsOneWidget);
      expect(find.text('Nutrition'), findsOneWidget);

      // Verify routing on card tap
      await tester.tap(find.text('Cardiovascular'));
      await tester.pumpAndSettle();

      // Check if navigated to Cardio placeholder
      expect(find.text('Cardio'), findsOneWidget);
    });
  });
}
