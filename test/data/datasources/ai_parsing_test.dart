import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/domain/entities/health_report.dart';

void main() {
  group('AI Parsing Tests', () {
    test('Simulate AI Report Parser (TrendAnalyzer logic)', () {
      // This simulates the logic in TrendAnalyzer to parse AI output
      final aiRawOutput = '''
      Here is your report:
      ```json
      {
        "summary": "Your values are stable.",
        "insights": ["Heart rate is excellent", "Magnesium in green range"]
      }
      ```
      Good luck for next week!
      ''';

      final jsonMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(aiRawOutput);

      expect(jsonMatch, isNotNull);

      final jsonString = jsonMatch!.group(0)!;
      final parsedMap = jsonDecode(jsonString) as Map<String, dynamic>;

      // Simulate adding the timestamp
      parsedMap['generatedAt'] = '2023-10-27T12:00:00.000Z';

      final report = HealthReport.fromJson(parsedMap);

      expect(report.summary, "Your values are stable.");
      expect(report.insights.length, 2);
      expect(report.insights[0], "Heart rate is excellent");
    });
  });
}
