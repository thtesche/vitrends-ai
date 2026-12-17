import 'dart:convert';

import '../../core/services/openai_chat_service.dart';
import '../../domain/entities/health_report.dart';
import '../../domain/entities/meal_nutrition.dart';
import '../../domain/entities/vital_data.dart';
import '../../domain/repositories/ai_repository.dart';

/// Trend- und Report-Analyse über den OpenAI-kompatiblen Client
/// (gleiche Basis-URL/Modell/Key-Quelle wie [AiService], also die
/// Einstellungen aus settings_provider/secure storage).
class TrendAnalyzer implements AiRepository {
  final OpenAiChatService _client;

  TrendAnalyzer({required this._client});

  Future<String> _generate(String prompt) async {
    if (!_client.isConfigured) {
      throw Exception(
        'Kein OpenAI-kompatibler Anbieter konfiguriert. '
        'Bitte Base-URL, Modell und API-Key in den Einstellungen hinterlegen.',
      );
    }
    return _client.chat(
      messages: [
        {'role': 'user', 'content': prompt},
      ],
    );
  }

  @override
  Future<String> analyzeTrends(
    List<VitalData> currentWeek,
    List<VitalData> previousWeek,
  ) async {
    final prompt =
        '''
    Analysiere die folgenden Gesundheitsdaten vergleichend zwischen der aktuellen 
    und der letzten Woche. Identifiziere Trends und formuliere sie in natürlicher Sprache.
    
    Aktuelle Woche:
    ${jsonEncode(currentWeek.map((e) => e.toJson()).toList())}
    
    Letzte Woche:
    ${jsonEncode(previousWeek.map((e) => e.toJson()).toList())}
    ''';

    return _generate(prompt);
  }

  @override
  Future<HealthReport> generateHealthReport(List<VitalData> data) async {
    final prompt =
        '''
    Erstelle einen wöchentlichen ViTrends-Gesundheitsbericht basierend auf diesen Daten.
    Antworte als reines JSON in folgendem Format:
    {
      "summary": "Kurze Zusammenfassung",
      "insights": ["Einsicht 1", "Einsicht 2"]
    }
    
    Daten:
    ${jsonEncode(data.map((e) => e.toJson()).toList())}
    ''';

    final responseText = await _generate(prompt);

    // Einfacher Parser. In Produktion besser einen robusten JSON Parser mit Fallbacks.
    final jsonMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(responseText);
    if (jsonMatch != null) {
      final jsonString = jsonMatch.group(0)!;
      try {
        return HealthReport.fromJson(
          jsonDecode(jsonString)
            ..['generatedAt'] = DateTime.now().toIso8601String(),
        );
      } catch (e) {
        throw Exception("Fehler beim Parsen des JSON-Reports: $e");
      }
    }
    throw Exception("Konnte kein valides JSON generieren.");
  }

  @override
  Future<MealNutrition> scanMealNutrition(String imagePath) async {
    // Hier würde noch der File(imagePath).readAsBytes() code für das Bild rein
    throw UnimplementedError("Meal Scan wird in Phase 2 implementiert");
  }
}
