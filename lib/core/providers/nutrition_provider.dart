import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/daily_nutrition.dart';
import '../utils/energy_target.dart';
import 'ai_provider.dart';
import 'body_provider.dart';
import 'settings_provider.dart';
import 'heart_rate_provider.dart';
import 'health_permission_provider.dart';
import 'data_provenance.dart';
import '../services/cancel_token.dart';
import '../services/app_log_service.dart';

import 'package:flutter/foundation.dart';

/// Language the AI should reply in, following the active app locale.
String _aiLanguage() {
  final locales = PlatformDispatcher.instance.locales;
  final code = locales.isNotEmpty ? locales.first.languageCode : 'de';
  return code == 'de' ? 'Deutsch' : 'English';
}

final nutritionProvider = FutureProvider<List<DailyNutrition>>((ref) async {
  final healthSource = ref.watch(healthDataSourceProvider);

  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
  final start = end
      .subtract(const Duration(days: 13))
      .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);

  try {
    return await healthSource.getDailyNutrition(start, end);
  } catch (e) {
    debugPrint("Error fetching nutrition data: $e");
    if (e.toString().contains('SecurityException') && ref.mounted) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    return [];
  }
});

/// Grundumsatz ermitteln: Mifflin-St Jeor aus Profil (Geschlecht, Groesse,
/// Alter) + liveem Gewicht. Faellt Geschlecht oder Gewicht weg, greift der
/// bisherige Pfad (Health-Connect-BMR, sonst 1800er-Fallback).
Future<double> _resolveBmr(Ref ref, UserSettings settings) async {
  // future awaiten statt watch: vermeidet Rebuild-Loops; das Tagesziel
  // wird bei Pull-to-Refresh/Profilaenderung ohnehin neu invalidiert.
  double? liveWeight;
  try {
    final weightResult = await ref.read(bodyWeightProvider.future);
    if (weightResult.data.isNotEmpty) {
      liveWeight = weightResult.data.last;
    }
  } catch (_) {
    liveWeight = null;
  }

  if (settings.gender != null && liveWeight != null && liveWeight > 0) {
    final age = DateTime.now().year - settings.birthYear;
    return mifflinStJeorBmr(
      weightKg: liveWeight,
      heightCm: settings.height * 100,
      ageYears: age,
      gender: settings.gender!,
    );
  }

  final healthSource = ref.watch(healthDataSourceProvider);
  double bmr = await healthSource.getLatestBMR();
  if (bmr <= 0) bmr = 1800.0; // Fallback
  return bmr;
}

final dailyEnergyTargetProvider = FutureProvider<double>((ref) async {
  final permissionState = ref.watch(healthPermissionProvider);
  if (permissionState.status == HealthPermissionStatus.denied) {
    throw Exception('Health permissions denied');
  }

  try {
    // Capture from `ref` before the async gaps to survive invalidation
    // (e.g. pull-to-refresh) while this provider is still awaiting.
    final settingsFuture = ref.watch(settingsProvider.future);
    final healthSource = ref.watch(healthDataSourceProvider);

    final settings = await settingsFuture;

    double bmr = await _resolveBmr(ref, settings);
    double activeEnergy = await healthSource.getActiveEnergyBurnedToday();

    // Baseline active energy from user's general activity level setting
    double baseActive = bmr * (settings.activityLevel.multiplier - 1.0);

    // Use real HealthConnect tracking, but fallback to baseActive if data is missing (0)
    double usedActiveEnergy = activeEnergy > baseActive
        ? activeEnergy
        : baseActive;

    double tef =
        (bmr + usedActiveEnergy) * 0.10; // Thermic Effect of Food (10%)
    final target = bmr + usedActiveEnergy + tef;
    return target;
  } catch (e) {
    debugPrint('Error calculating daily energy target: $e');
    if (ref.mounted && e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
      rethrow;
    }
    // Fallback to a sensible default if the entire pipeline fails but it's not a security issue
    return 2000.0;
  }
});

final historicalEnergyTargetsProvider =
    FutureProvider<VitalDataResult<List<double>>>((ref) async {
      final permissionState = ref.watch(healthPermissionProvider);
      if (permissionState.status == HealthPermissionStatus.denied) {
        return VitalDataResult.generated(List.filled(14, 2000.0));
      }

      try {
        // Capture everything from `ref` before the async gaps: if this provider
        // is invalidated (e.g. pull-to-refresh) while awaiting, the ref is
        // disposed and any further ref usage throws a StateError.
        final healthSource = ref.watch(healthDataSourceProvider);
        final todayTargetFuture = ref.watch(dailyEnergyTargetProvider.future);
        final settingsFuture = ref.watch(settingsProvider.future);

        // Await the daily target first. This ensures we don't trigger concurrent
        // permission requests for Health Connect which can crash the plugin.
        final todayTarget = await todayTargetFuture;

        final settings = await settingsFuture;

        double bmr = await _resolveBmr(ref, settings);

        final now = DateTime.now();
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        final start = end
            .subtract(const Duration(days: 13))
            .copyWith(
              hour: 0,
              minute: 0,
              second: 0,
              millisecond: 0,
              microsecond: 0,
            );

        final historicalActive = await healthSource
            .getHistoricalActiveEnergyBurned(start, end);

        double baseActive = bmr * (settings.activityLevel.multiplier - 1.0);

        final sortedDates = historicalActive.keys.toList()..sort();

        List<double> targets = [];
        for (final date in sortedDates) {
          double activeEnergy = historicalActive[date] ?? 0.0;
          double usedActiveEnergy = activeEnergy > baseActive
              ? activeEnergy
              : baseActive;
          double tef = (bmr + usedActiveEnergy) * 0.10;
          final target = bmr + usedActiveEnergy + tef;
          targets.add(target);
        }

        // Fallback safely if empty
        if (targets.isEmpty) {
          return VitalDataResult.generated(List.filled(14, todayTarget));
        }

        return VitalDataResult.real(targets);
      } catch (e) {
        debugPrint('Error fetching historical energy targets: $e');
        if (ref.mounted && e.toString().contains('SecurityException')) {
          ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
        }
        // Always fall back safely so we don't break the UI
        return VitalDataResult.generated(List.filled(14, 2000.0));
      }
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

final magnesiumTargetProvider = FutureProvider<double>((ref) async {
  final healthSource = ref.watch(healthDataSourceProvider);
  final isWorkoutToday = await healthSource.hasHighIntensityWorkoutToday();

  double baseTarget = 350.0; // mg
  if (isWorkoutToday) {
    baseTarget += 100.0;
  }
  return baseTarget;
});

final calciumTargetProvider = FutureProvider<double>((ref) async {
  return 1000.0; // mg, DGE-Empfehlung für Erwachsene
});

final vitaminDTargetProvider = FutureProvider<double>((ref) async {
  return 25.0; // µg (= 1000 IE), gängige Empfehlung
});

final nutritionAiInsightProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  final token = CancelToken();
  ref.onDispose(() => token.cancel());

  final nutritionAsync = ref.watch(nutritionProvider);
  final historicalTargetsAsync = ref.watch(historicalEnergyTargetsProvider);

  // If still loading, return a loading indicator or wait
  if (nutritionAsync.isLoading || historicalTargetsAsync.isLoading) {
    return null; // Return null while loading to show a shimmer or empty state
  }

  final nutritionData = nutritionAsync.value ?? [];
  final historicalTargets = historicalTargetsAsync.value?.data ?? [];

  if (nutritionData.isEmpty) {
    return 'Nicht genug Daten für Analyse.';
  }

  // Calculate averages for the last 13 FULL days (excluding today),
  // nur Tage mit echten Daten (leere Tage verzerren die Øwerte)
  final fullDaysData =
      (nutritionData.length > 1
              ? nutritionData.sublist(0, nutritionData.length - 1)
              : nutritionData)
          .where(_hasNutritionData)
          .toList();

  if (fullDaysData.isEmpty) {
    return 'Nicht genug Daten für Analyse.';
  }

  // Nur die letzten N erfassten Tage werten: alte, unvollständige Tage
  // (z. B. Test-Scans vor dem eigentlichen Loggen) dürfen den Durchschnitt
  // nicht dauerhaft verzerren.
  const insightDays = 3;
  final recentDays = fullDaysData.length > insightDays
      ? fullDaysData.sublist(fullDaysData.length - insightDays)
      : fullDaysData;

  double totalKcal = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFat = 0;
  double totalMagnesium = 0;

  for (final day in recentDays) {
    totalKcal += day.kcal;
    totalProtein += day.protein;
    totalCarbs += day.carbs;
    totalFat += day.fat;
    totalMagnesium += day.magnesium;
  }

  final days = recentDays.length;
  AppLogService.instance.info(
    'NutritionInsight',
    'Pro Tag: ${fullDaysData.map((d) => '${d.date.toLocal().toString().substring(0, 10)}=${d.kcal.toStringAsFixed(0)}').join(', ')}',
  );
  final avgKcal = totalKcal / days;
  final avgProtein = totalProtein / days;
  final avgCarbs = totalCarbs / days;
  final avgFat = totalFat / days;
  final avgMagnesium = totalMagnesium / days;

  // Very loose check - if average is basically 0, skip
  if (avgKcal < 10) return 'Nicht genug Daten für Analyse.';

  final fullDaysTargets = historicalTargets.length > 1
      ? historicalTargets.sublist(0, historicalTargets.length - 1)
      : historicalTargets;
  final avgTarget =
      fullDaysTargets.reduce((a, b) => a + b) / fullDaysTargets.length;

  AppLogService.instance.info(
    'NutritionInsight',
    'Prompt-Werte: $days/${fullDaysData.length} Tage, Ø ${avgKcal.toStringAsFixed(0)} kcal '
        'vs. Ziel Ø ${avgTarget.toStringAsFixed(0)} kcal | Protein ${avgProtein.toStringAsFixed(0)}g | '
        'Kohlenhydrate ${avgCarbs.toStringAsFixed(0)}g | Fett ${avgFat.toStringAsFixed(0)}g',
  );

  final prompt = _aiLanguage() == 'English'
      ? '''
You are a personal AI health assistant named ViTrends.
Analyze the nutrition data (last $days days with logged data, excluding today) of a user and give a short, motivating insight.

User context:
- Calorie goal (avg): ${avgTarget.toStringAsFixed(0)} kcal
- Average calories ($days days): ${avgKcal.toStringAsFixed(0)} kcal
- Average protein ($days days): ${avgProtein.toStringAsFixed(0)} g
- Average carbs ($days days): ${avgCarbs.toStringAsFixed(0)} g
- Average fat ($days days): ${avgFat.toStringAsFixed(0)} g
- Average magnesium ($days days): ${avgMagnesium.toStringAsFixed(0)} mg

Task:
Give ONE single, short, motivating or informative sentence (max 15 words) analysing or commenting on these values.
Respond with the bare text only (no Markdown, no emojis at the start).
'''
      : '''
Du bist ein persönlicher KI-Gesundheitsassistent namens ViTrends.
Analysiere die Ernährungsdaten (die letzten $days Tage mit erfassten Daten, ohne heute) eines Nutzers und gib einen kurzen, motivierenden Insight.

Nutzer-Kontext:
- Kalorien-Ziel (ø): ${avgTarget.toStringAsFixed(0)} kcal
- Durchschnittl. Kalorien ($days Tage): ${avgKcal.toStringAsFixed(0)} kcal
- Durchschnittl. Protein ($days Tage): ${avgProtein.toStringAsFixed(0)} g
- Durchschnittl. Kohlenhydrate ($days Tage): ${avgCarbs.toStringAsFixed(0)} g
- Durchschnittl. Fett ($days Tage): ${avgFat.toStringAsFixed(0)} g
- Durchschnittl. Magnesium ($days Tage): ${avgMagnesium.toStringAsFixed(0)} mg

Aufgabe:
Bitte gib mir EINEN EINZIGEN, kurzen, motivierenden oder informativen Satz (max. 15 Wörter), der diese Werte analysiert oder kommentiert.
Antworte NUR mit dem nackten Text (kein Markdown, keine Emojis am Anfang).
Beispiel: "Gute Protein-Zufuhr, achte auf das Fett."
''';

  final aiService = ref.read(aiServiceProvider);
  try {
    final response = await aiService.generateText(prompt, cancelToken: token);
    return response?.trim();
  } catch (e) {
    debugPrint("Error fetching nutrition AI insight: $e");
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

  try {
    return await healthSource.getDailyNutrition(start, end);
  } catch (e) {
    debugPrint("Error fetching nutrition detail data: $e");
    if (e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    return [];
  }
});

String? _cachedMacroInsight;

/// True wenn am Tag überhaupt Nährwertdaten erfasst wurden (leere Tage
/// dürfen nicht in Durchschnitten mitzählen).
bool _hasNutritionData(DailyNutrition day) =>
    day.kcal > 0 ||
    day.protein > 0 ||
    day.carbs > 0 ||
    day.fat > 0 ||
    day.calcium > 0 ||
    day.vitaminD > 0 ||
    day.magnesium > 0;

final nutritionMacroInsightProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  final token = CancelToken();
  ref.onDispose(() => token.cancel());

  final nutritionAsync = ref.watch(nutritionDetailProvider);
  final heartRateAsync = ref.watch(heartRateDetailProvider);

  if (nutritionAsync.isLoading || heartRateAsync.isLoading) {
    return null;
  }

  if (_cachedMacroInsight != null &&
      _cachedMacroInsight != 'Nicht genug Daten für Analyse.' &&
      _cachedMacroInsight != 'Analyse fehlgeschlagen.') {
    return _cachedMacroInsight;
  }

  final nutritionData = nutritionAsync.value ?? [];
  // Only real measurements count for the correlation; generated
  // sample data must not feed the AI insight.
  final heartRateResult = heartRateAsync.value;
  final heartRateData =
      (heartRateResult != null && heartRateResult.source == DataSourceKind.real)
      ? heartRateResult.data
      : <HeartRateData>[];

  if (nutritionData.isEmpty) {
    return 'Nicht genug Daten für Analyse.';
  }

  // Nur Tage mit echten Daten aggregieren (leere Tage verzerren die Øwerte)
  final dataDays = nutritionData.where(_hasNutritionData).toList();
  if (dataDays.isEmpty) {
    return 'Nicht genug Daten für Analyse.';
  }

  // Calculate 30-day nutrition averages
  double totalKcal = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFat = 0;
  double totalMagnesium = 0;
  double totalCalcium = 0;
  double totalVitaminD = 0;

  for (final day in dataDays) {
    totalKcal += day.kcal;
    totalProtein += day.protein;
    totalCarbs += day.carbs;
    totalFat += day.fat;
    totalMagnesium += day.magnesium;
    totalCalcium += day.calcium;
    totalVitaminD += day.vitaminD;
  }

  final days = dataDays.length;
  final avgKcal = totalKcal / days;

  // Very loose check - if average is basically 0, skip
  if (avgKcal < 10) return 'Nicht genug Daten für Analyse.';

  final avgProtein = totalProtein / days;
  final avgCarbs = totalCarbs / days;
  final avgFat = totalFat / days;
  final avgMagnesium = totalMagnesium / days;
  final avgCalcium = totalCalcium / days;
  final avgVitaminD = totalVitaminD / days;

  final avgHr = heartRateData.isEmpty
      ? 0.0
      : heartRateData.map((e) => e.value).reduce((a, b) => a + b) /
            heartRateData.length;

  final prompt = _aiLanguage() == 'English'
      ? '''
You are a personal AI fitness analyst named ViTrends.
Analyze 30 days of nutrition and heart rate data of a user. Find a possible (instructive) correlation between the macronutrient distribution and the average resting heart rate.

User data (30-day average):
- Calories: ${avgKcal.toStringAsFixed(0)} kcal
- Protein: ${avgProtein.toStringAsFixed(0)} g
- Carbs: ${avgCarbs.toStringAsFixed(0)} g
- Fat: ${avgFat.toStringAsFixed(0)} g
- Magnesium: ${avgMagnesium.toStringAsFixed(0)} mg
- Calcium: ${avgCalcium.toStringAsFixed(0)} mg
- Vitamin D: ${avgVitaminD.toStringAsFixed(0)} µg
- Resting heart rate: ${avgHr > 0 ? "${avgHr.toStringAsFixed(0)} bpm" : "N/A"}

Task:
Create a single motivating insight card (2-3 sentences).
Comment on the percentage distribution of the macros (derived from the absolute values) and draw a fictional, science-sounding but easily understandable connection to their effects on metabolism or resting heart rate.
Output ONLY the bare text (no Markdown).
'''
      : '''
Du bist ein persönlicher KI-Fitness-Analyst namens ViTrends.
Analysiere die 30-Tage Ernährungs- und Herzfrequenzdaten eines Nutzers. Finde eine mögliche (lehrreiche) Korrelation zwischen der Makronährstoffverteilung und der durchschnittlichen Ruheherzfrequenz.

Nutzer-Daten (30 Tage Durchschnitt):
- Kalorien: ${avgKcal.toStringAsFixed(0)} kcal
- Protein: ${avgProtein.toStringAsFixed(0)} g
- Kohlenhydrate: ${avgCarbs.toStringAsFixed(0)} g
- Fett: ${avgFat.toStringAsFixed(0)} g
- Magnesium: ${avgMagnesium.toStringAsFixed(0)} mg
- Calcium: ${avgCalcium.toStringAsFixed(0)} mg
- Vitamin D: ${avgVitaminD.toStringAsFixed(0)} µg
- Ruheherzfrequenz: ${avgHr > 0 ? "${avgHr.toStringAsFixed(0)} bpm" : "Nicht verfügbar"}

Aufgabe:
Erstelle eine einzige motivierende Insight-Card (2-3 Sätze). 
Kommentiere die prozentuale Verteilung der Makros (aus den absoluten Werten) und ziehe eine fiktive, wissenschaftlich klingende, aber leicht verständliche Verbindung zu dessen Auswirkungen auf den Stoffwechsel oder den Ruhepuls.
Gib NUR den blanken Text aus (kein Markdown).
''';

  final aiService = ref.read(aiServiceProvider);
  try {
    final response = await aiService.generateText(prompt, cancelToken: token);
    _cachedMacroInsight = response?.trim();
    return _cachedMacroInsight;
  } catch (e) {
    debugPrint("Error fetching nutrition macro insight: $e");
    return _aiLanguage() == 'English'
        ? 'Analysis failed.'
        : 'Analyse fehlgeschlagen.';
  }
});
