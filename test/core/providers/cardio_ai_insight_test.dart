import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/core/providers/ai_insights_provider.dart';
import 'package:vitrends_ai/core/providers/heart_rate_provider.dart';
import 'package:vitrends_ai/core/providers/blood_pressure_provider.dart';
import 'package:vitrends_ai/core/providers/settings_provider.dart';
import 'package:vitrends_ai/core/providers/ai_provider.dart';
import 'package:vitrends_ai/core/providers/data_provenance.dart';
import 'package:vitrends_ai/core/services/ai_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/domain/models/nutrition_result.dart';
import 'package:vitrends_ai/core/services/cancel_token.dart';

class MockAiService implements AiService {
  String? lastPrompt;
  @override
  Future<String?> generateText(
    String prompt, {
    CancelToken? cancelToken,
  }) async {
    lastPrompt = prompt;
    return "Analysierter Cardio-Insight.";
  }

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
  group('CardioAiInsightProvider Tests', () {
    test('calculates age and BMI correctly and calls AI service', () async {
      final mockAiService = MockAiService();

      final container = ProviderContainer(
        overrides: [
          aiServiceProvider.overrideWithValue(mockAiService),
          settingsProvider.overrideWith(() => MockSettingsNotifier()),
          heartRateDetailProvider.overrideWith(
            (ref) => Future.value(
              VitalDataResult.real([
                HeartRateData(
                  60,
                  DateTime.now().subtract(const Duration(days: 2)),
                ),
                HeartRateData(
                  65,
                  DateTime.now().subtract(const Duration(days: 1)),
                ),
                HeartRateData(58, DateTime.now()),
              ]),
            ),
          ),
          bloodPressureDetailProvider.overrideWith(
            (ref) => Future.value(
              VitalDataResult.real([
                BloodPressureData(120, 80, DateTime.now()),
              ]),
            ),
          ),
        ],
      );

      final subscription = container.listen(
        cardioAiInsightProvider,
        (previous, next) {},
        fireImmediately: true,
      );

      final result = await container.read(cardioAiInsightProvider.future);

      expect(result, "Analysierter Cardio-Insight.");
      expect(
        mockAiService.lastPrompt,
        anyOf(contains("Alter: 36 Jahre"), contains("Age: 36 years")),
      );
      expect(mockAiService.lastPrompt, contains("BMI: 24.5"));
      expect(
        mockAiService.lastPrompt,
        anyOf(contains("Durchschnitt 61 bpm"), contains("average 61 bpm")),
      );
      expect(
        mockAiService.lastPrompt,
        anyOf(contains("Bereich 58-65 bpm"), contains("range 58-65 bpm")),
      );
      expect(
        mockAiService.lastPrompt,
        anyOf(
          contains("Blutdruck: 120/80 mmHg"),
          contains("blood pressure: 120/80 mmHg"),
        ),
      );

      subscription.close();
      container.dispose();
    });

    test('returns null if no data is available', () async {
      final mockAiService = MockAiService();

      final container = ProviderContainer(
        overrides: [
          aiServiceProvider.overrideWithValue(mockAiService),
          settingsProvider.overrideWith(() => MockSettingsNotifier()),
          heartRateDetailProvider.overrideWith(
            (ref) => Future.value(VitalDataResult.real(<HeartRateData>[])),
          ),
          bloodPressureDetailProvider.overrideWith(
            (ref) => Future.value(VitalDataResult.real(<BloodPressureData>[])),
          ),
        ],
      );

      final subscription = container.listen(
        cardioAiInsightProvider,
        (previous, next) {},
        fireImmediately: true,
      );

      final result = await container.read(cardioAiInsightProvider.future);

      expect(result, isNull);

      subscription.close();
      container.dispose();
    });
  });
}
