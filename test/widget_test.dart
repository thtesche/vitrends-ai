import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/presentation/pages/vitrends_dashboard_page.dart';

void main() {
  testWidgets('App renders Dashboard Page directly without auth', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ViTrendsApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify that the Dashboard Page is displayed since auth is removed
    expect(find.byType(ViTrendsDashboardPage), findsWidgets);
  });
}
