import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/core/providers/ai_insights_provider.dart';
import 'package:vitrends_ai/core/providers/ai_provider.dart';
import 'package:vitrends_ai/core/providers/settings_provider.dart';
import 'package:vitrends_ai/core/providers/nutrition_provider.dart';
import 'package:vitrends_ai/core/services/ai_service.dart';
import 'package:vitrends_ai/core/services/cancel_token.dart';
import 'package:vitrends_ai/domain/models/nutrition_result.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class MockAiService implements AiService {
  String? lastPrompt;
  String mockResponse = '''
SUMMARY: Du bist auf einem guten Weg.
INSIGHT|❤️|Herzfrequenz|Dein Ruhepuls ist stabil bei 60 bpm.
INSIGHT|🏃|Aktivität|Du hast dein Ziel von 10.000 Schritten erreicht.
INSIGHT|😴|Schlaf|Du hast 8 Stunden geschlafen, was ideal ist.
''';

  @override
  Future<String?> generateText(
    String prompt, {
    CancelToken? cancelToken,
  }) async {
    lastPrompt = prompt;
    return mockResponse;
  }

  @override
  Future<String?> generateContent(
    List<Content> contents, {
    CancelToken? cancelToken,
  }) async => null;

  @override
  Future<NutritionResult?> analyzeFoodImage(
    String imagePath, {
    String? additionalContext,
    CancelToken? cancelToken,
    DietaryPreference? dietaryPreference,
    void Function(String)? onThinking,
    String? previousResultName,
  }) async => null;
}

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
  group('AiInsightsNotifier Tests', () {
    test('fetchInsights correctly parses AI response', () async {
      final mockAiService = MockAiService();
      final container = ProviderContainer(
        overrides: [
          aiServiceProvider.overrideWithValue(mockAiService),
          settingsProvider.overrideWith(() => MockSettingsNotifier()),
          dailyEnergyTargetProvider.overrideWith((ref) => Future.value(2500.0)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(aiInsightsProvider.notifier);

      // Initially null
      expect(container.read(aiInsightsProvider).value, isNull);

      await notifier.fetchInsights();

      final state = container.read(aiInsightsProvider).value;
      expect(state, isNotNull);
      expect(state!.summary, 'Du bist auf einem guten Weg.');
      expect(state.insights.length, 3);
      expect(state.insights[0].title, 'Herzfrequenz');
      expect(state.insights[1].title, 'Aktivität');
      expect(state.insights[2].title, 'Schlaf');

      expect(
        mockAiService.lastPrompt,
        contains('Der Nutzer ist 36 Jahre alt.'),
      );
      expect(mockAiService.lastPrompt, contains('Ruhepuls-Ziel: 60.0 bpm'));
    });

    test('fetchInsights handles error response', () async {
      final mockAiService = MockAiService();
      mockAiService.mockResponse =
          ''; // Empty response triggers exception in notifier

      final container = ProviderContainer(
        overrides: [
          aiServiceProvider.overrideWithValue(mockAiService),
          settingsProvider.overrideWith(() => MockSettingsNotifier()),
          dailyEnergyTargetProvider.overrideWith((ref) => Future.value(2500.0)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(aiInsightsProvider.notifier);

      await notifier.fetchInsights();

      final state = container.read(aiInsightsProvider);
      expect(state.hasError, isTrue);
    });

    test('_parseInsights handles malformed response with fallback', () async {
      final mockAiService = MockAiService();
      mockAiService.mockResponse = 'Dies ist ein Freitext ohne Format.';

      final container = ProviderContainer(
        overrides: [
          aiServiceProvider.overrideWithValue(mockAiService),
          settingsProvider.overrideWith(() => MockSettingsNotifier()),
          dailyEnergyTargetProvider.overrideWith((ref) => Future.value(2500.0)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(aiInsightsProvider.notifier);
      await notifier.fetchInsights();

      final state = container.read(aiInsightsProvider).value;
      expect(state!.insights.length, 1);
      expect(state.insights[0].title, 'Gemini Analyse');
      expect(state.insights[0].content, contains('Dies ist ein Freitext'));
    });
  });
}
