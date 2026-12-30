import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/core/utils/energy_units.dart';

void main() {
  group('normalizeKcal', () {
    test('normale kcal-Werte bleiben unveraendert', () {
      expect(normalizeKcal(450), 450);
      expect(normalizeKcal(3999), 3999);
    });

    test('Werte ueber 4000 gelten als kJ und werden umgerechnet', () {
      expect(normalizeKcal(5000), closeTo(5000 / 4.184, 1e-9));
      expect(normalizeKcal(8368), closeTo(2000, 1e-9));
    });

    test('0, negativ oder fehlend ergibt 0', () {
      expect(normalizeKcal(0), 0);
      expect(normalizeKcal(null), 0);
      expect(normalizeKcal(-10), 0);
    });
  });
}
