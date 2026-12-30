/// Normalisiert Energiewerte aus Health Connect/HealthKit auf kcal.
///
/// Manche Fremd-Quellen (z. B. Wearable-/Apple-Syncs) schreiben die
/// Energiefelder in kJ statt kcal. Werte ueber [kJThreshold] gelten daher
/// als kJ und werden in kcal umgerechnet (1 kcal = 4.184 kJ). Die
/// Untergrenze waehlt echte Extremmahlzeiten (>4000 kcal) aus.
double normalizeKcal(double? raw) {
  if (raw == null || raw <= 0) return 0.0;
  if (raw > kJThreshold) return raw / 4.184;
  return raw;
}

/// Schwelle, ab der ein "kcal"-Wert als kJ interpretiert wird.
const double kJThreshold = 4000;
