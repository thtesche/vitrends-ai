import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:vitrends_ai/core/providers/meal_log_provider.dart';
import 'package:vitrends_ai/domain/entities/eaten_meal.dart';
import 'package:vitrends_ai/presentation/pages/food_list_page.dart';

EatenMeal _meal(String name, int hour) => EatenMeal(
  uuid: name,
  name: name,
  kcal: 100,
  protein: 10,
  fat: 5,
  carbs: 10,
  timestamp: DateTime.now().copyWith(hour: hour, minute: 0),
  recordType: 'NUTRITION',
);

void main() {
  testWidgets('Dunkle Schokoladenstuecke (165 kcal, E 2.2, F 13, KH 12.5): '
      'Makrozeile zeigt keine vertauschten Felder', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mealLogProvider.overrideWith(
            (ref) => Future.value([
              EatenMeal(
                uuid: 'choco',
                name: 'Dunkle Schokoladenstuecke',
                kcal: 165,
                protein: 2.2,
                fat: 13,
                carbs: 12.5,
                timestamp: DateTime.now(),
                recordType: 'NUTRITION',
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: const FoodListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('165 kcal • Eiw 2.2 g • Fette: 13.0 g • Kohlenh 12.5 g'),
      findsOneWidget,
    );
    // Uhrzeit (Startzeit) steht genau EINMAL unter dem Eintrag.
    final timeMatches = find.textContaining(RegExp(r'\d{2}:\d{2}'));
    expect(timeMatches, findsExactly(1));
  });

  testWidgets('Mahlzeiten desselben Tags: neueste zuerst (20, 12, 08)', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mealLogProvider.overrideWith(
            (ref) => Future.value([
              _meal('Fruehstueck', 8),
              _meal('Mittagessen', 12),
              _meal('Abendessen', 20),
            ]),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: const FoodListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final yAbend = tester.getTopLeft(find.text('Abendessen')).dy;
    final yMittag = tester.getTopLeft(find.text('Mittagessen')).dy;
    final yFrueh = tester.getTopLeft(find.text('Fruehstueck')).dy;

    // Sichtreihenfolge oben -> unten: 20, 12, 08
    expect(yAbend < yMittag, isTrue);
    expect(yMittag < yFrueh, isTrue);

    // Segment-Header ebenfalls in dieser Reihenfolge
    final yAbendSeg = tester.getTopLeft(find.text('Abend')).dy;
    final yMittagSeg = tester.getTopLeft(find.text('Mittag')).dy;
    final yFruehSeg = tester.getTopLeft(find.text('Vormittag')).dy;
    expect(yAbendSeg < yMittagSeg, isTrue);
    expect(yMittagSeg < yFruehSeg, isTrue);
  });
}
