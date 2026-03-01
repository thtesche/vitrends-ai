import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/domain/entities/health_report.dart';

void main() {
  group('AI Parsing Tests', () {
    test('Simulate AI Report Parser (TrendAnalyzer logic)', () {
      // Dies simuliert die Logik im TrendAnalyzer, um AI-Output zu parsen
      final aiRawOutput = '''
      Hier ist dein Bericht:
      ```json
      {
        "summary": "Deine Werte sind stabil.",
        "insights": ["Puls ist exzellent", "Magnesium im grünen Bereich"]
      }
      ```
      Viel Erfolg für die nächste Woche!
      ''';

      final jsonMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(aiRawOutput);
      
      expect(jsonMatch, isNotNull);
      
      final jsonString = jsonMatch!.group(0)!;
      final parsedMap = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // Simuliere Hinzufügen des Timestamps
      parsedMap['generatedAt'] = '2023-10-27T12:00:00.000Z';
      
      final report = HealthReport.fromJson(parsedMap);
      
      expect(report.summary, "Deine Werte sind stabil.");
      expect(report.insights.length, 2);
      expect(report.insights[0], "Puls ist exzellent");
    });
  });
}
