import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/daily_nutrition.dart';
import 'ai_provider.dart';
import 'settings_provider.dart';
import 'heart_rate_provider.dart';
import 'package:flutter/foundation.dart';

final nutritionProvider = FutureProvider<List<DailyNutrition>>((ref) async {
  final healthSource = ref.watch(healthDataSourceProvider);

  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
  final start = end
      .subtract(const Duration(days: 6))
      .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);

  return await healthSource.getDailyNutrition(start, end);
});

final dailyEnergyTargetProvider = FutureProvider<double>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  final healthSource = ref.watch(healthDataSourceProvider);

  double bmr = await healthSource.getLatestBMR();
  if (bmr <= 0) bmr = 1800.0; // Fallback

  double activeEnergy = await healthSource.getActiveEnergyBurnedToday();

  // Baseline active energy from user's general activity level setting
  double baseActive = bmr * (settings.activityLevel.multiplier - 1.0);

  // Use real HealthConnect tracking, but fallback to baseActive if smartwatch/data missing
  double usedActiveEnergy = activeEnergy > baseActive
      ? activeEnergy
      : baseActive;

  double tef = (bmr + usedActiveEnergy) * 0.10; // Thermic Effect of Food (10%)

  return bmr + usedActiveEnergy + tef;
});

final proteinMinimumTargetProvider = FutureProvider<double>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  final dailyTarget = await ref.watch(dailyEnergyTargetProvider.future);

  double proteinFactor = 1.0;
  switch (settings.activityLevel) {
    case ActivityLevel.sedentary:
      proteinFactor = 1.0;
      break;
    case ActivityLevel.lightlyActive:
      proteinFactor = 1.2;
      break;
    case ActivityLevel.moderatelyActive:
      proteinFactor = 1.5;
      break;
    case ActivityLevel.veryActive:
      proteinFactor = 1.8;
      break;
    case ActivityLevel.extraActive:
      proteinFactor = 2.0;
      break;
  }

  final proteinBody = settings.weight * proteinFactor;
  final proteinCals = (dailyTarget * 0.15) / 4.0;

  return proteinBody > proteinCals ? proteinBody : proteinCals;
});

final nutritionAiInsightProvider = FutureProvider<String?>((ref) async {
  final nutritionData = await ref.watch(nutritionProvider.future);

  if (nutritionData.isEmpty) {
    return 'Nicht genug Daten für Analyse.';
  }

  // Calculate 7-day averages
  double totalKcal = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFat = 0;

  for (final day in nutritionData) {
    totalKcal += day.kcal;
    totalProtein += day.protein;
    totalCarbs += day.carbs;
    totalFat += day.fat;
  }

  final days = nutritionData.length;
  final avgKcal = totalKcal / days;
  final avgProtein = totalProtein / days;
  final avgCarbs = totalCarbs / days;
  final avgFat = totalFat / days;

  // Very loose check - if average is basically 0, skip
  if (avgKcal < 10) return 'Nicht genug Daten für Analyse.';

  final dailyTarget = await ref.watch(dailyEnergyTargetProvider.future);

  final prompt =
      '''
Du bist ein persönlicher KI-Gesundheitsassistent namens ViTrends.
Analysiere die Ernährungsdaten (letzte 7 Tage) eines Nutzers und gib einen kurzen, motivierenden Insight.

Nutzer-Kontext:
- Kalorien-Ziel: ${dailyTarget.toStringAsFixed(0)} kcal
- Durchschnittl. Kalorien (7 Tage): ${avgKcal.toStringAsFixed(0)} kcal
- Durchschnittl. Protein (7 Tage): ${avgProtein.toStringAsFixed(0)} g
- Durchschnittl. Kohlenhydrate (7 Tage): ${avgCarbs.toStringAsFixed(0)} g
- Durchschnittl. Fett (7 Tage): ${avgFat.toStringAsFixed(0)} g

Aufgabe:
Gib einen motivierenden und professionellen Insight in 1-2 kurzen Sätzen.
Bewerte inhaltlich die Werte für Protein, Kohlenhydrate und Fett.
Lobe gute Entwicklungen oder gib einen kleinen, freundlichen Hinweis.
Antworte NUR mit dem Text des Insights (kein Markdown, keine Emojis am Anfang, blanker Text).
''';

  final aiService = ref.read(aiServiceProvider);
  try {
    final response = await aiService.generateText(prompt);
    return response?.trim();
  } catch (e) {
    debugPrint("Error fetching nutrition AI insight: \$e");
    return 'Analyse fehlgeschlagen.';
  }
});

final nutritionDetailProvider = FutureProvider<List<DailyNutrition>>((
  ref,
) async {
  final healthSource = ref.watch(healthDataSourceProvider);

  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
  final start = end
      .subtract(const Duration(days: 29)) // 30 days total
      .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);

  return await healthSource.getDailyNutrition(start, end);
});

String? _cachedMacroInsight;

final nutritionMacroInsightProvider = FutureProvider<String?>((ref) async {
  if (_cachedMacroInsight != null &&
      _cachedMacroInsight != 'Nicht genug Daten für Analyse.' &&
      _cachedMacroInsight != 'Analyse fehlgeschlagen.') {
    return _cachedMacroInsight;
  }

  final nutritionData = await ref.watch(nutritionDetailProvider.future);
  final heartRateData = await ref.watch(heartRateDetailProvider.future);

  if (nutritionData.isEmpty) {
    return 'Nicht genug Daten für Analyse.';
  }

  // Calculate 30-day nutrition averages
  double totalKcal = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFat = 0;

  for (final day in nutritionData) {
    totalKcal += day.kcal;
    totalProtein += day.protein;
    totalCarbs += day.carbs;
    totalFat += day.fat;
  }

  final days = nutritionData.length;
  final avgKcal = totalKcal / days;

  // Very loose check - if average is basically 0, skip
  if (avgKcal < 10) return 'Nicht genug Daten für Analyse.';

  final avgProtein = totalProtein / days;
  final avgCarbs = totalCarbs / days;
  final avgFat = totalFat / days;

  final avgHr = heartRateData.isEmpty
      ? 0.0
      : heartRateData.map((e) => e.value).reduce((a, b) => a + b) /
            heartRateData.length;

  final prompt =
      '''
Du bist ein persönlicher KI-Fitness-Analyst namens ViTrends.
Analysiere die 30-Tage Ernährungs- und Herzfrequenzdaten eines Nutzers. Finde eine mögliche (lehrreiche) Korrelation zwischen der Makronährstoffverteilung und der durchschnittlichen Ruheherzfrequenz.

Nutzer-Daten (30 Tage Durchschnitt):
- Kalorien: ${avgKcal.toStringAsFixed(0)} kcal
- Protein: ${avgProtein.toStringAsFixed(0)} g
- Kohlenhydrate: ${avgCarbs.toStringAsFixed(0)} g
- Fett: ${avgFat.toStringAsFixed(0)} g
- Ruheherzfrequenz: ${avgHr > 0 ? "\${avgHr.toStringAsFixed(0)} bpm" : "Nicht verfügbar"}

Aufgabe:
Erstelle eine einzige motivierende Insight-Card (2-3 Sätze). 
Kommentiere die prozentuale Verteilung der Makros (aus den absoluten Werten) und ziehe eine fiktive, wissenschaftlich klingende, aber leicht verständliche Verbindung zu dessen Auswirkungen auf den Stoffwechsel oder den Ruhepuls.
Gib NUR den blanken Text aus (kein Markdown).
''';

  final aiService = ref.read(aiServiceProvider);
  try {
    final response = await aiService.generateText(prompt);
    _cachedMacroInsight = response?.trim();
    return _cachedMacroInsight;
  } catch (e) {
    debugPrint("Error fetching nutrition macro insight: \$e");
    return 'Analyse fehlgeschlagen.';
  }
});
