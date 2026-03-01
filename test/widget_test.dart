import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/presentation/pages/login_page.dart';
import 'package:vitrends_ai/core/providers/auth_provider.dart';

void main() {
  testWidgets('App renders Login Page for unauthenticated user', (
    WidgetTester tester,
  ) async {
    // Override the stream provider to immediately return an unauthenticated (null) state
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: const ViTrendsApp(),
      ),
    );

    // Initial pump shows the Loading Scaffold, then we wait for the stream value
    await tester.pumpAndSettle();

    // Verify that the title on the LoginPage is loaded
    expect(find.text('Welcome to ViTrends AI'), findsOneWidget);

    // Verify that the Login Page is displayed, not the dashboard
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
