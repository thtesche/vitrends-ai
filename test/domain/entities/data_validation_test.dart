import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/domain/entities/vital_data.dart';
import 'package:vitrends_ai/domain/entities/health_report.dart';

void main() {
  group('Entity Implementation Tests', () {
    test('VitalData Creation', () {
      final vitalData = VitalData(
        id: '123',
        type: 'steps',
        value: 5000.0,
        unit: 'count',
        timestamp: DateTime.parse('2023-10-27T10:00:00.000Z'),
      );

      expect(vitalData.id, '123');
      expect(vitalData.type, 'steps');
      expect(vitalData.value, 5000.0);
    });

    test('HealthReport Creation', () {
      final report = HealthReport(
        summary: 'Gute Woche!',
        insights: ['Mehr Schritte gemacht', 'Besserer Schlaf'],
        generatedAt: DateTime.parse('2023-10-28T10:00:00.000Z'),
      );

      expect(report.summary, 'Gute Woche!');
      expect(report.insights.length, 2);
    });
  });
}
