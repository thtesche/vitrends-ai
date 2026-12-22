import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:vitrends_ai/presentation/pages/vitrends_dashboard_page.dart';
import 'package:vitrends_ai/presentation/widgets/smart_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vitrends_ai/core/providers/heart_rate_provider.dart';
import 'package:vitrends_ai/core/providers/nutrition_provider.dart';
import 'package:vitrends_ai/core/providers/water_provider.dart';
import 'package:vitrends_ai/core/providers/body_provider.dart';
import 'package:vitrends_ai/core/providers/settings_provider.dart';
import 'package:vitrends_ai/core/providers/sleep_provider.dart';
import 'package:vitrends_ai/core/providers/steps_provider.dart';
import 'package:vitrends_ai/core/providers/data_provenance.dart';
import 'package:vitrends_ai/domain/entities/daily_nutrition.dart';

class MockSettingsNotifier extends SettingsNotifier {
  @override
  Future<UserSettings> build() async {
    return UserSettings(
      birthYear: 1990,
      height: 1.75,
      weight: 75.0,
      heartRateTarget: 60.0,
      activityTarget: 10000,
      sleepTarget: 8.0,
    );
  }
}

void main() {
  group('ViTrendsDashboardPage Tests', () {
    testWidgets('renders 6 tiles in a Grid and 2 fixed ActionCards', (
      WidgetTester tester,
    ) async {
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
              (ref) => Future.value(
                VitalDataResult.real([
                  HeartRateData(60.0, DateTime.now()),
                  HeartRateData(
                    60.0,
                    DateTime.now().subtract(const Duration(days: 5)),
                  ),
                  HeartRateData(
                    62.0,
                    DateTime.now().subtract(const Duration(days: 4)),
                  ),
                  HeartRateData(
                    61.0,
                    DateTime.now().subtract(const Duration(days: 3)),
                  ),
                  HeartRateData(
                    59.0,
                    DateTime.now().subtract(const Duration(days: 2)),
                  ),
                  HeartRateData(
                    60.0,
                    DateTime.now().subtract(const Duration(days: 1)),
                  ),
                ]),
              ),
            ),
            heartRateInsightProvider.overrideWith(
              (ref) => Future.value('All good'),
            ),
            settingsProvider.overrideWith(() => MockSettingsNotifier()),
            nutritionProvider.overrideWith(
              (ref) => Future.value([
                DailyNutrition(
                  date: DateTime.now(),
                  kcal: 2000,
                  protein: 150,
                  carbs: 250,
                  fat: 70,
                ),
              ]),
            ),
            nutritionAiInsightProvider.overrideWith(
              (ref) => Future.value('Nutrition is fine'),
            ),
            waterProvider.overrideWith(
              (ref) => Future.value(VitalDataResult.real([2.0, 2.5, 2.2])),
            ),
            bodyWeightProvider.overrideWith(
              (ref) => Future.value(VitalDataResult.real([75.0, 74.8, 75.2])),
            ),
            sleepProvider.overrideWith((ref) {
              final now = DateTime.now();
              return Future.value([
                SleepNight(
                  start: now.subtract(const Duration(days: 1, hours: 16)),
                  end: now.subtract(
                    const Duration(days: 1, hours: 8, minutes: 40),
                  ),
                ),
                SleepNight(
                  start: now.subtract(const Duration(hours: 16)),
                  end: now.subtract(const Duration(hours: 8)),
                ),
              ]);
            }),
            stepsProvider.overrideWith(
              (ref) =>
                  Future.value([8000, 9000, 7500, 10000, 9543, 8800, 9100]),
            ),
          ],
          child: MaterialApp.router(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('de'), Locale('en')],
            locale: const Locale('de'),
            routerConfig: testRouter,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify individual SmartCard titles
      expect(find.text('Ruhepuls'), findsOneWidget);
      expect(find.text('Aktivität'), findsOneWidget);

      final scrollable = find.byType(Scrollable).first;

      await tester.dragUntilVisible(
        find.text('Schlaf'),
        scrollable,
        const Offset(0, -200),
      );
      expect(find.text('Schlaf'), findsOneWidget);

      await tester.dragUntilVisible(
        find.text('Ernährung'),
        scrollable,
        const Offset(0, -200),
      );
      expect(find.text('Ernährung'), findsOneWidget);

      await tester.dragUntilVisible(
        find.text('Wasser'),
        scrollable,
        const Offset(0, -200),
      );
      expect(find.text('Wasser'), findsOneWidget);

      await tester.dragUntilVisible(
        find.text('Körper'),
        scrollable,
        const Offset(0, -200),
      );
      expect(find.text('Körper'), findsOneWidget);

      // Verify action cards are ALWAYS visible at the bottom (fixed row)
      expect(find.text('Favoriten'), findsOneWidget);
      expect(find.text('Sofort hinzufügen'), findsOneWidget);
      expect(find.text('Foodscanner'), findsOneWidget);
      expect(find.text('KI-Analyse'), findsOneWidget);

      // Verify routing on card tap (scroll back up)
      await tester.dragUntilVisible(
        find.text('Ruhepuls'),
        scrollable,
        const Offset(0, 1000), // Larger offset to be safe
      );
      // Tap the SmartCard instead of the text to ensure it's hit correctly
      await tester.tap(
        find.ancestor(
          of: find.text('Ruhepuls'),
          matching: find.byType(SmartCard),
        ),
      );
      await tester.pumpAndSettle();

      // Check if navigated to Cardio placeholder
      expect(find.text('Cardio'), findsOneWidget);
    });
  });
}
