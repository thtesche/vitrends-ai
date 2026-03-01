import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/presentation/pages/vitrends_dashboard_page.dart';

void main() {
  testWidgets('ViTrends Dashboard UI Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: ViTrendsApp()));

    // Verify that the title is loaded
    expect(find.text('ViTrends AI'), findsOneWidget);
    
    // Verify that the Dashboard is displayed
    expect(find.byType(ViTrendsDashboardPage), findsOneWidget);
  });
}
