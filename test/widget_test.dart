import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/presentation/pages/vitrends_dashboard_page.dart';
import 'package:vitrends_ai/core/providers/heart_rate_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App renders Dashboard Page directly without auth', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          heartRateProvider.overrideWith((ref) => Future.value([60.0])),
          heartRateInsightProvider.overrideWith((ref) => Future.value('mock')),
        ],
        child: const ViTrendsApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify that the Dashboard Page is displayed since auth is removed
    expect(find.byType(ViTrendsDashboardPage), findsWidgets);
  });
}
