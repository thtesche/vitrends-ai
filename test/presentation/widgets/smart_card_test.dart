import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/presentation/widgets/smart_card.dart';

void main() {
  group('SmartCard Widget Tests', () {
    testWidgets('renders SmartCard with correct data', (
      WidgetTester tester,
    ) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartCard(
              title: 'Test Card',
              icon: Icons.monitor_heart,
              primaryValue: '123',
              secondaryLabel: 'Unit',
              trendData: const [10, 20, 30],
              accentColor: Colors.blue,
              aiInsightText: 'Insight Text',
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      // Verify header
      expect(find.text('Test Card'), findsOneWidget);
      expect(find.byIcon(Icons.monitor_heart), findsOneWidget);

      // Verify content
      expect(find.text('123'), findsOneWidget);
      expect(find.text('Unit'), findsOneWidget);
      expect(find.text('Insight Text'), findsOneWidget);

      // Verify tap
      await tester.tap(find.byType(SmartCard));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('renders SmartCard without AI insight text', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartCard(
              title: 'No Insight',
              icon: Icons.star,
              primaryValue: '456',
              secondaryLabel: 'Count',
              trendData: const [1, 2, 3],
              accentColor: Colors.red,
              aiInsightText: '', // Empty text
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('No Insight'), findsOneWidget);

      // Insight should not be found
      expect(find.text('Insight Text'), findsNothing);
    });
  });
}
