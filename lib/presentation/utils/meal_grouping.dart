import 'package:intl/intl.dart';

import '../../domain/entities/eaten_meal.dart';

/// Tagesabschnitt innerhalb eines Tages.
enum MealSegment { morning, midday, evening }

/// Eine Mahlzeit gehoert zum Segment:
///  * Vormittag: 04:00-11:59
///  * Mittag:    12:00-16:59
///  * Abend:     17:00-23:59
///  * 00:00-03:59: wird dem Vormittag des Vortages zugeordnet
///    (Datum + Segment rutschen also um einen "Tag" mit 04:00-Grenze).
MealSegment mealSegment(DateTime timestamp) {
  final h = timestamp.hour;
  // 00:00-03:59 zaehlt zum Vormittag des Vortages.
  if (h < 4 || (h >= 4 && h < 12)) return MealSegment.morning;
  if (h >= 12 && h < 17) return MealSegment.midday;
  return MealSegment.evening;
}

/// Das effektive Datum inkl. 04:00-Vortagsverschiebung fuer Nacht-Mahlzeiten.
DateTime mealEffectiveDate(DateTime timestamp) {
  final local = timestamp.toLocal();
  if (local.hour < 4) {
    return DateTime(
      local.year,
      local.month,
      local.day,
    ).subtract(const Duration(days: 1));
  }
  return DateTime(local.year, local.month, local.day);
}

/// Mahlzeiten, nach Tag (neuestes zuerst) und darin nach Segment
/// (Vormittag -> Mittag -> Abend) gruppiert.
class MealDayGroup {
  final DateTime date;
  final Map<MealSegment, List<EatenMeal>> bySegment;

  const MealDayGroup({required this.date, required this.bySegment});

  List<MealSegment> get segments => bySegment.keys.toList();
}

/// Tageslabel in der App-Sprache (unabhaengig vom Geraete-Locale).
String formatDayLabel(DateTime date, String languageCode) {
  final formatter = DateFormat.yMMMMEEEEd(languageCode);
  return formatter.format(date);
}

/// Uhrzeit im Mahlzeiten-Tile in der App-Sprache.
String formatMealTime(DateTime dateTime, String languageCode) {
  return DateFormat.Hm(languageCode).format(dateTime);
}

List<MealDayGroup> groupMealsByDay(List<EatenMeal> meals) {
  final byDate = <DateTime, Map<MealSegment, List<EatenMeal>>>{};
  for (final meal in meals) {
    final date = mealEffectiveDate(meal.timestamp);
    final segment = mealSegment(meal.timestamp);
    byDate
        .putIfAbsent(date, () => <MealSegment, List<EatenMeal>>{})
        .putIfAbsent(segment, () => <EatenMeal>[])
        .add(meal);
  }

  final sortedDates = byDate.keys.toList()..sort((a, b) => b.compareTo(a));

  return [
    for (final date in sortedDates)
      MealDayGroup(
        date: date,
        bySegment: {
          // Sichtreihenfolge: neueste Segment zuerst (Abend -> Vormittag),
          // damit die letzte Mahlzeit eines Tages immer oben steht.
          for (final segment in [
            MealSegment.evening,
            MealSegment.midday,
            MealSegment.morning,
          ])
            if ((byDate[date]![segment] ?? const []).isNotEmpty)
              // Defense-in-depth: innerhalb Tag/Segment newest-first,
              // unabhaengig von der Eingabereihenfolge.
              segment: (byDate[date]![segment]!
                ..sort((a, b) => b.timestamp.compareTo(a.timestamp))),
        },
      ),
  ];
}
