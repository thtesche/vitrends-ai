import '../providers/settings_provider.dart';

/// Grundumsatz nach Mifflin-St Jeor (kcal/Tag).
///
/// maennlich: 10*kg + 6.25*cm - 5*Jahre + 5
/// weiblich:  10*kg + 6.25*cm - 5*Jahre - 161
double mifflinStJeorBmr({
  required double weightKg,
  required double heightCm,
  required int ageYears,
  required Gender gender,
}) {
  final base = 10 * weightKg + 6.25 * heightCm - 5 * ageYears;
  return gender == Gender.male ? base + 5 : base - 161;
}

/// Tagesziel: Grundumsatz + Aktivitaet + Thermischer Effekt (10 %).
///
/// Aktivitaet = max(gemessene Active Energy, BMR*(Faktor-1)); die
/// gemessene Health-Connect-Aktivität ersetzt also nur den Pauschalwert,
/// wenn sie hoeher ist (nie doppelt ueberetzt, nie unter dem Faktor).
double energyTargetFromBmr({
  required double bmr,
  required double activityMultiplier,
  required double measuredActiveEnergy,
}) {
  final baseActive = bmr * (activityMultiplier - 1.0);
  final usedActive = measuredActiveEnergy > baseActive
      ? measuredActiveEnergy
      : baseActive;
  final tef = (bmr + usedActive) * 0.10;
  return bmr + usedActive + tef;
}
