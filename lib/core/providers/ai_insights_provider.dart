import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ai_provider.dart';
import 'settings_provider.dart';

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

/// Parses the structured text response from Gemini into an [AiHealthBriefing].
AiHealthBriefing _parseInsights(String rawText) {
  // Gemini returns structured lines, e.g.:
  // SUMMARY: ...
  // INSIGHT|❤️|Herzfrequenz|Dein Ruhepuls ist sehr stabil...
  // INSIGHT|🏃|Aktivität|Du hast ...
  final lines = rawText
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  String summary = 'Gemini hat deine Daten analysiert.';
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
    insights.add(
      AiInsight(emoji: '🤖', title: 'Gemini Analyse', content: rawText),
    );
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

    // Read the settings from the provider
    final settings = await ref.read(settingsProvider.future);

    // Model: gemini-2.5-pro (via AiService)
    final prompt =
        '''
Du bist ein persönlicher KI-Gesundheitsassistent namens ViTrends.
Analysiere hypothetische Gesundheitsdaten einer Person und gib dir heute 3 Insights.

Berücksichtige dabei die persönlichen Ziele des Nutzers:
- Ruhepuls-Ziel: ${settings.heartRateTarget} bpm
- Aktivitäts-Ziel: ${settings.activityTarget} Schritte
- Schlaf-Ziel: ${settings.sleepTarget} Stunden
- Ernährungs-Ziel: ${settings.nutritionTarget} kcal

Antworte AUSSCHLIESSLICH in diesem Format (kein Markdown, keine Erklärungen):
SUMMARY: Kurze Zusammenfassung in einem Satz.
INSIGHT|❤️|Herzfrequenz|Ein konkreter Satz über den Ruhepuls-Trend.
INSIGHT|🏃|Aktivität|Ein konkreter Satz über Schritte und Bewegung.
INSIGHT|😴|Schlaf|Ein konkreter Satz über die Schlafqualität.
''';

    state = await AsyncValue.guard(() async {
      final rawText = await aiService.generateText(prompt);
      if (rawText == null || rawText.isEmpty) {
        throw Exception('Keine Antwort von Gemini erhalten.');
      }
      return _parseInsights(rawText);
    });
  }

  void reset() {
    state = const AsyncData(null);
  }
}

final aiInsightsProvider =
    AsyncNotifierProvider<AiInsightsNotifier, AiHealthBriefing?>(
      AiInsightsNotifier.new,
    );
