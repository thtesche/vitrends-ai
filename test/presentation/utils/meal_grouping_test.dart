import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vitrends_ai/domain/entities/eaten_meal.dart';
import 'package:vitrends_ai/presentation/utils/meal_grouping.dart';

EatenMeal _meal(int hour, {int day = 28, int month = 12, int year = 2026}) {
  return EatenMeal(
    uuid: '$year-$month-$day-$hour',
    name: 'Mahlzeit $hour',
    kcal: 100,
    protein: 10,
    fat: 5,
    carbs: 10,
    timestamp: DateTime(year, month, day, hour),
    recordType: 'NUTRITION',
  );
}

void main() {
  group('mealSegment', () {
    test('04:00-11:59 -> Vormittag', () {
      expect(mealSegment(DateTime(2026, 12, 28, 4)), MealSegment.morning);
      expect(mealSegment(DateTime(2026, 12, 28, 11, 59)), MealSegment.morning);
    });
    test('12:00-16:59 -> Mittag', () {
      expect(mealSegment(DateTime(2026, 12, 28, 12)), MealSegment.midday);
      expect(mealSegment(DateTime(2026, 12, 28, 16, 59)), MealSegment.midday);
    });
    test('17:00-23:59 -> Abend', () {
      expect(mealSegment(DateTime(2026, 12, 28, 17)), MealSegment.evening);
      expect(mealSegment(DateTime(2026, 12, 28, 23, 59)), MealSegment.evening);
    });
  });

  group('mealEffectiveDate', () {
    test('00:00-03:59 gehoert zum Vortag', () {
      expect(
        mealEffectiveDate(DateTime(2026, 12, 29, 2)),
        DateTime(2026, 12, 28),
      );
    });
    test('ab 04:00 gilt das eigene Datum', () {
      expect(
        mealEffectiveDate(DateTime(2026, 12, 29, 4)),
        DateTime(2026, 12, 29),
      );
    });
  });

  group('formatDayLabel', () {
    setUpAll(() async {
      await initializeDateFormatting();
    });

    test('deutsch unabhaengig vom Geraete-Locale', () {
      final label = formatDayLabel(DateTime(2026, 12, 29), 'de');
      expect(label, 'Dienstag, 29. Dezember 2026');
    });

    test('englisch unabhaengig vom Geraete-Locale', () {
      final label = formatDayLabel(DateTime(2026, 12, 29), 'en');
      expect(label, 'Tuesday, December 29, 2026');
    });

    test('Uhrzeit mit App-Locale formatieren', () {
      expect(
        formatMealTime(DateTime(2026, 12, 29, 12, 5), 'de'),
        startsWith('12:05'),
      );
      expect(
        formatMealTime(DateTime(2026, 12, 29, 12, 5), 'en'),
        startsWith('12:05'),
      );
    });
  });

  group('groupMealsByDay', () {
    test('gruppiert nach Tag (neuestes zuerst) und Segment-Reihenfolge', () {
      final groups = groupMealsByDay([
        _meal(8), // 28.12. Vormittag
        _meal(13), // 28.12. Mittag
        _meal(2, day: 29), // 29.12. 02:00 -> zaehlt als 28.12. Vormittag
        _meal(19, day: 27), // 27.12. Abend
      ]);

      expect(groups.length, 2);
      expect(groups[0].date, DateTime(2026, 12, 28));
      expect(groups[1].date, DateTime(2026, 12, 27));

      expect(groups[0].segments, [MealSegment.midday, MealSegment.morning]);
      expect(groups[0].bySegment[MealSegment.morning]!.length, 2);
      expect(groups[1].segments, [MealSegment.evening]);
    });

    test(
      'innerhalb Segments newest-first, auch bei aelterer Eingabereihenfolge',
      () {
        final groups = groupMealsByDay([
          _meal(8), // 08:00 (aelter)
          _meal(10), // 10:00 (neuer)
          _meal(6), // 06:00 (aeltester)
        ]);
        final morning = groups[0].bySegment[MealSegment.morning]!;
        expect(morning.map((m) => m.timestamp.hour).toList(), [10, 8, 6]);
      },
    );

    test('leere Liste ergibt keine Gruppen', () {
      expect(groupMealsByDay([]), isEmpty);
    });
  });
}
