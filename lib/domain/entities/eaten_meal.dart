/// Eine per Health Connect / HealthKit gespeicherte Mahlzeit.
class EatenMeal {
  final String uuid;
  final String name;
  final double kcal;
  final double protein;
  final double fat;
  final double carbs;
  final DateTime timestamp;

  /// Name des Health-Record-Typs (z. B. "NUTRITION" oder
  /// "DIETARY_ENERGY_CONSUMED"), fuer Loeschen noetig.
  final String recordType;

  const EatenMeal({
    required this.uuid,
    required this.name,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.timestamp,
    required this.recordType,
  });
}
