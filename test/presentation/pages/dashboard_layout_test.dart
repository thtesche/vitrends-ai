import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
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
  testWidgets('Dashboard has exactly 6 health tiles and 2 action cards', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    // Set a larger surface size to ensure all cards are built
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          heartRateProvider.overrideWith(
            (ref) => Future.value(VitalDataResult.real(<HeartRateData>[])),
          ),
          heartRateInsightProvider.overrideWith((ref) => Future.value('')),
          settingsProvider.overrideWith(() => MockSettingsNotifier()),
          nutritionProvider.overrideWith((ref) => Future.value([])),
          nutritionAiInsightProvider.overrideWith((ref) => Future.value('')),
          waterProvider.overrideWith(
            (ref) => Future.value(VitalDataResult.real(<double>[])),
          ),
          bodyWeightProvider.overrideWith(
            (ref) => Future.value(VitalDataResult.real(<double>[])),
          ),
          sleepProvider.overrideWith((ref) {
            final now = DateTime.now();
            return Future.value([
              SleepNight(
                start: now.subtract(const Duration(hours: 16)),
                end: now.subtract(const Duration(hours: 8, minutes: 40)),
              ),
            ]);
          }),
          stepsProvider.overrideWith((ref) => Future.value(<int>[])),
        ],
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [Locale('de'), Locale('en')],
          locale: const Locale('en'),
          home: ViTrendsDashboardPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Verify health metric cards (SmartCard)
    // There should be exactly 6 (Resting Heart Rate, Activity, Sleep, Nutrition, Water, Body)
    expect(find.byType(SmartCard, skipOffstage: false), findsNWidgets(6));

    // 2. Verify action cards (Custom Widget _ActionCard is private, so we look for unique text)
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Food Scanner'), findsOneWidget);

    // 5. Verify the existence of the bottom SafeArea with top: false
    expect(
      find.byWidgetPredicate((widget) => widget is SafeArea && !widget.top),
      findsOneWidget,
    );
  });
}
