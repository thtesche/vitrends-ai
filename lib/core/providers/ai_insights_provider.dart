import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:math' as math; // Added for math.min and math.max

import 'ai_provider.dart';
import 'settings_provider.dart';
import 'heart_rate_provider.dart';
import 'blood_pressure_provider.dart';
import 'nutrition_provider.dart';
import 'data_provenance.dart';
import '../services/cancel_token.dart';

import 'package:flutter/foundation.dart';

/// Language the AI should reply in, following the active app locale.
String _aiLanguage() {
  final locales = PlatformDispatcher.instance.locales;
  final code = locales.isNotEmpty ? locales.first.languageCode : 'de';
  return code == 'de' ? 'Deutsch' : 'English';
}

/// Language the AI should reply in, following the active app locale.

/// Represents a single AI-generated insight card.
class AiInsight {
  final String title;
  final String content;
  final String emoji;

  const AiInsight({
    required this.title,
    required this.content,
    required this.emoji,
  });
}

/// Holds the full AI health briefing for the Dashboard.
class AiHealthBriefing {
  final String summary;
  final List<AiInsight> insights;

  const AiHealthBriefing({required this.summary, required this.insights});
}

/// Parses the structured text response of the AI into an [AiHealthBriefing].
AiHealthBriefing _parseInsights(String rawText) {
  // The model returns structured lines, e.g.:
  // SUMMARY: ...
  // INSIGHT|❤️|Herzfrequenz|Dein Ruhepuls ist sehr stabil...
  // INSIGHT|🏃|Aktivität|Du hast ...
  final lines = rawText
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  String summary = 'Die KI hat deine Daten analysiert.';
  final insights = <AiInsight>[];

  for (final line in lines) {
    if (line.startsWith('SUMMARY:')) {
      summary = line.substring('SUMMARY:'.length).trim();
    } else if (line.startsWith('INSIGHT|')) {
      final parts = line.split('|');
      if (parts.length >= 4) {
        insights.add(
          AiInsight(emoji: parts[1], title: parts[2], content: parts[3]),
        );
      }
    }
  }

  if (insights.isEmpty) {
    // Fallback: wrap the whole text as one insight
    insights.add(AiInsight(emoji: '🤖', title: 'KI Analyse', content: rawText));
  }

  return AiHealthBriefing(summary: summary, insights: insights);
}

/// AsyncNotifier that fetches AI insights when triggered.
class AiInsightsNotifier extends AsyncNotifier<AiHealthBriefing?> {
  @override
  Future<AiHealthBriefing?> build() async {
    // Start with null – no data fetched yet
    return null;
  }

  Future<void> fetchInsights() async {
    state = const AsyncLoading();
    final aiService = ref.read(aiServiceProvider);

    final token = CancelToken();
    ref.onDispose(() => token.cancel());

    // Read the settings from the provider
    final settings = await ref.read(settingsProvider.future);
    final dailyTarget = await ref.read(dailyEnergyTargetProvider.future);
    final age = DateTime.now().year - settings.birthYear;

    // Modell aus den Einstellungen (via AiService)
    final prompt = _aiLanguage() == 'English'
        ? '''
You are a personal AI health assistant named ViTrends.
The user is $age years old.
Analyze the health data and give 3 insights for today.

Consider the user's personal goals:
- Resting heart rate goal: ${settings.heartRateTarget} bpm
- Activity goal: ${settings.activityTarget} steps
- Sleep goal: ${settings.sleepTarget} hours
- Nutrition goal: ${dailyTarget.toStringAsFixed(0)} kcal

Consider the user's age for a medically plausible interpretation of the trends.

Respond ONLY in English and in exactly this format (no Markdown, no explanations):
SUMMARY: <one sentence>
INSIGHT|❤️|<title>|<one sentence>
INSIGHT|🏃|<title>|<one sentence>
INSIGHT|😴|<title>|<one sentence>
'''
        : '''
Du bist ein persönlicher KI-Gesundheitsassistent namens ViTrends.
Der Nutzer ist $age Jahre alt.
Analysiere die Gesundheitsdaten und gib heute 3 Insights.

Berücksichtige dabei die persönlichen Ziele des Nutzers:
- Ruhepuls-Ziel: ${settings.heartRateTarget} bpm
- Aktivitäts-Ziel: ${settings.activityTarget} Schritte
- Schlaf-Ziel: ${settings.sleepTarget} Stunden
- Ernährungs-Ziel: ${dailyTarget.toStringAsFixed(0)} kcal

Berücksichtige das Alter des Nutzers für eine medizinisch plausible Einordnung der Trends.

Antworte AUSSCHLIESSLICH in $_aiLanguage() und exakt in diesem Format (kein Markdown, keine Erklärungen):
SUMMARY: <ein Satz>
INSIGHT|❤️|<Titel>|<ein Satz>
INSIGHT|🏃|<Titel>|<ein Satz>
INSIGHT|😴|<Titel>|<ein Satz>
''';

    state = await AsyncValue.guard(() async {
      final rawText = await aiService.generateText(prompt, cancelToken: token);
      if (rawText == null || rawText.isEmpty) {
        throw Exception('Keine KI-Antwort erhalten.');
      }
      return _parseInsights(rawText);
    });
  }

  void reset() {
    state = const AsyncData(null);
  }
}

final aiInsightsProvider =
    AsyncNotifierProvider.autoDispose<AiInsightsNotifier, AiHealthBriefing?>(
      AiInsightsNotifier.new,
    );

final cardioAiInsightProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  final token = CancelToken();
  ref.onDispose(() => token.cancel());

  final heartRatesAsync = ref.watch(heartRateDetailProvider);
  final bpDataAsync = ref.watch(bloodPressureDetailProvider);
  final settingsAsync = ref.watch(settingsProvider);

  if (heartRatesAsync is AsyncLoading ||
      bpDataAsync is AsyncLoading ||
      settingsAsync is AsyncLoading) {
    return null;
  }

  // Only real measurements feed the insight; generated sample data
  // must not be presented as the user's actual values.
  final heartRateResult = heartRatesAsync.value;
  final bpResult = bpDataAsync.value;
  final heartRates =
      (heartRateResult != null && heartRateResult.source == DataSourceKind.real)
      ? heartRateResult.data
      : <HeartRateData>[];
  final bpData = (bpResult != null && bpResult.source == DataSourceKind.real)
      ? bpResult.data
      : <BloodPressureData>[];
  final settings = settingsAsync.value ?? UserSettings();

  if (heartRates.isEmpty && bpData.isEmpty) {
    return null;
  }

  // Calculate Age
  final currentYear = DateTime.now().year;
  final age = currentYear - settings.birthYear;

  // Calculate BMI: weight (kg) / (height (m) * height (m))
  final bmi = settings.height > 0
      ? settings.weight / (settings.height * settings.height)
      : 0.0;

  final avgHR = heartRates.isEmpty
      ? 0
      : (heartRates.map((e) => e.value).reduce((a, b) => a + b) /
                heartRates.length)
            .toInt();
  final minHR = heartRates.isEmpty
      ? 0
      : heartRates.map((e) => e.value).reduce(math.min).toInt();
  final maxHR = heartRates.isEmpty
      ? 0
      : heartRates.map((e) => e.value).reduce(math.max).toInt();

  final lastBP = bpData.isNotEmpty
      ? "${bpData.last.systolic.toInt()}/${bpData.last.diastolic.toInt()}"
      : "unbekannt";

  final prompt = _aiLanguage() == 'English'
      ? '''
You are a personal AI health assistant named ViTrends.
Analyze the cardiovascular data (last 30 days) of a user and give one concise insight.

User context:
- Age: $age years
- BMI: ${bmi.toStringAsFixed(1)}
- Resting heart rate (30 days): average $avgHR bpm, range $minHR-$maxHR bpm
- Latest blood pressure: $lastBP mmHg
- Resting heart rate goal: ${settings.heartRateTarget} bpm

Task:
Give a professional, motivating insight in 2-3 sentences. Refer to trends or goal achievement.
Use the age ($age years) and BMI (${bmi.toStringAsFixed(1)}) explicitly for a medically sound, personalized assessment.

Respond ONLY in English with the text of the insight (no Markdown, no formatting).
'''
      : '''
Du bist ein persönlicher KI-Gesundheitsassistent namens ViTrends.
Analysiere die Herz-Kreislauf-Daten (letzte 30 Tage) eines Nutzers und gib einen prägnanten Insight.

Nutzer-Kontext:
- Alter: $age Jahre
- BMI: ${bmi.toStringAsFixed(1)}
- Ruhepuls (30 Tage): Durchschnitt $avgHR bpm, Bereich $minHR-$maxHR bpm
- Letzter Blutdruck: $lastBP mmHg
- Ruhepuls-Ziel: ${settings.heartRateTarget} bpm

Aufgabe:
Gib einen professionellen, motivierenden Insight in 2-3 Sätzen. Beziehe dich auf die Trends oder das Erreichen von Zielen. 
Nutze das Alter ($age Jahre) und den BMI (${bmi.toStringAsFixed(1)}) explizit für eine medizinisch fundierte und personalisierte Einschätzung.

Antworte NUR in $_aiLanguage() mit dem Text des Insights (kein Markdown, keine Formatierung).
''';

  final aiService = ref.read(aiServiceProvider);
  try {
    final response = await aiService.generateText(prompt, cancelToken: token);
    debugPrint('Cardio-AI-Rohantwort: ${response?.trim()}');
    return response?.trim();
  } catch (e) {
    debugPrint("Error fetching cardio AI insight: $e");
    return null;
  }
});
