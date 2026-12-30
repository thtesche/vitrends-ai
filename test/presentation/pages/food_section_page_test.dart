import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:go_router/go_router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:vitrends_ai/presentation/pages/food_section_page.dart';
import 'package:vitrends_ai/core/providers/nutrition_provider.dart';
import 'package:vitrends_ai/domain/entities/daily_nutrition.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/essen',
      routes: [
        GoRoute(
          path: '/essen',
          builder: (context, state) => const FoodSectionPage(),
        ),
        GoRoute(
          path: '/nutrition',
          builder: (context, state) => const Scaffold(body: Text('Details')),
        ),
        GoRoute(
          path: '/food-list',
          builder: (context, state) => const Scaffold(body: Text('Liste')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          nutritionProvider.overrideWith(
            (ref) => Future.value([
              DailyNutrition(
                date: DateTime.now(),
                kcal: 2100,
                protein: 140,
                carbs: 240,
                fat: 80,
              ),
            ]),
          ),
          nutritionAiInsightProvider.overrideWith(
            (ref) => Future.value('Gute Werte'),
          ),
          dailyEnergyTargetProvider.overrideWith((ref) => Future.value(2983.0)),
        ],
        child: MaterialApp.router(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows nutrition card and list tile', (tester) async {
    await pumpPage(tester);

    expect(find.text('Ernährung'), findsOneWidget);
    expect(find.text('2100'), findsOneWidget);
    expect(find.text('Gegessene Sachen'), findsOneWidget);
    expect(
      find.text('In Health Connect gespeicherte Mahlzeiten'),
      findsOneWidget,
    );
    expect(find.text('Ziel: 2983 kcal'), findsOneWidget);
  });

  testWidgets('list tile navigates to the food list', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Gegessene Sachen'));
    await tester.pumpAndSettle();

    expect(find.text('Liste'), findsOneWidget);
  });
}
