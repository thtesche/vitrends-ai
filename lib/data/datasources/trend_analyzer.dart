import 'dart:convert';
import 'package:firebase_vertexai/firebase_vertexai.dart';
import '../../domain/entities/health_report.dart';
import '../../domain/entities/meal_nutrition.dart';
import '../../domain/entities/vital_data.dart';
import '../../domain/repositories/ai_repository.dart';

class TrendAnalyzer implements AiRepository {
  final GenerativeModel _model;

  // wir nutzen gemini-1.5-flash wie gefordert
  TrendAnalyzer()
      : _model = FirebaseVertexAI.instance.generativeModel(
          model: 'gemini-1.5-flash',
        );

  @override
  Future<String> analyzeTrends(
      List<VitalData> currentWeek, List<VitalData> previousWeek) async {
    final prompt = '''
    Analysiere die folgenden Gesundheitsdaten vergleichend zwischen der aktuellen 
    und der letzten Woche. Identifiziere Trends und formuliere sie in natürlicher Sprache.
    
    Aktuelle Woche:
    ${jsonEncode(currentWeek.map((e) => e.toJson()).toList())}
    
    Letzte Woche:
    ${jsonEncode(previousWeek.map((e) => e.toJson()).toList())}
    ''';

    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text ?? "Keine Analyse möglich.";
  }

  @override
  Future<HealthReport> generateHealthReport(List<VitalData> data) async {
    final prompt = '''
    Erstelle einen wöchentlichen ViTrends-Gesundheitsbericht basierend auf diesen Daten.
    Antworte als reines JSON in folgendem Format:
    {
      "summary": "Kurze Zusammenfassung",
      "insights": ["Einsicht 1", "Einsicht 2"]
    }
    
    Daten:
    ${jsonEncode(data.map((e) => e.toJson()).toList())}
    ''';

    final response = await _model.generateContent([Content.text(prompt)]);
    final responseText = response.text ?? "{}";
    
    // Einfacher Parser. In Produktion besser einen robusten JSON Parser mit Fallbacks.
    final jsonMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(responseText);
    if (jsonMatch != null) {
      final jsonString = jsonMatch.group(0)!;
      try {
             return HealthReport.fromJson(jsonDecode(jsonString)..['generatedAt'] = DateTime.now().toIso8601String());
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
