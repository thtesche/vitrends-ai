import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/core/providers/settings_provider.dart';
import 'package:vitrends_ai/core/utils/energy_target.dart';

void main() {
  group('mifflinStJeorBmr', () {
    test('maennlich: 10*kg + 6.25*cm - 5*Jahre + 5', () {
      final bmr = mifflinStJeorBmr(
        weightKg: 80,
        heightCm: 180,
        ageYears: 36,
        gender: Gender.male,
      );
      // 800 + 1125 - 180 + 5 = 1750
      expect(bmr, 1750);
    });

    test('weiblich: 10*kg + 6.25*cm - 5*Jahre - 161', () {
      final bmr = mifflinStJeorBmr(
        weightKg: 60,
        heightCm: 165,
        ageYears: 30,
        gender: Gender.female,
      );
      // 600 + 1031.25 - 150 - 161 = 1320.25
      expect(bmr, closeTo(1320.25, 0.001));
    });
  });

  group('energyTargetFromBmr', () {
    test('gemessene Aktivitaet unter Pauschalwert -> Pauschalwert', () {
      // BMR 1750, Faktor 1.55 -> baseActive 962.5; gemessen 300 -> 962.5
      final target = energyTargetFromBmr(
        bmr: 1750,
        activityMultiplier: 1.55,
        measuredActiveEnergy: 300,
      );
      // tef = (1750 + 962.5) * 0.1 = 271.25
      expect(target, closeTo(1750 + 962.5 + 271.25, 0.001));
    });

    test('gemessene Aktivitaet hoeher -> gemessener Wert', () {
      final target = energyTargetFromBmr(
        bmr: 1750,
        activityMultiplier: 1.55,
        measuredActiveEnergy: 1200,
      );
      // tef = (1750 + 1200) * 0.1 = 295
      expect(target, closeTo(1750 + 1200 + 295, 0.001));
    });
  });
}
