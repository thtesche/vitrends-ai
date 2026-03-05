import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import '../../domain/entities/vital_data.dart';
import '../../domain/repositories/health_repository.dart';
import '../../domain/models/nutrition_result.dart';

class LocalHealthDataSource implements HealthRepository {
  final Health _health;

  LocalHealthDataSource({Health? health}) : _health = health ?? Health();

  @override
  Future<List<VitalData>> getVitalData(
    DateTime start,
    DateTime end,
    String type, {
    List<HealthDataType>? types,
  }) async {
    final typesToFetch =
        types ??
        [
          HealthDataType.STEPS,
          HealthDataType.HEART_RATE,
          HealthDataType.RESTING_HEART_RATE,
          HealthDataType.SLEEP_SESSION,
          HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
          HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
          HealthDataType.HEIGHT,
          HealthDataType.WEIGHT,
        ];

    final permissions = List.filled(typesToFetch.length, HealthDataAccess.READ);

    bool? hasPermissions = await _health.hasPermissions(
      typesToFetch,
      permissions: permissions,
    );
    hasPermissions ??= false;

    if (!hasPermissions) {
      bool authorized = await _health.requestAuthorization(
        typesToFetch,
        permissions: permissions,
      );
      if (!authorized) {
        throw Exception("Keine Berechtigung für Health-Daten.");
      }
    }

    List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
      types: typesToFetch,
      startTime: start,
      endTime: end,
    );

    healthData = Health().removeDuplicates(healthData);

    return healthData.map((data) {
      double value = 0;
      if (data.value is NumericHealthValue) {
        value = (data.value as NumericHealthValue).numericValue.toDouble();
      }
      return VitalData(
        id: data.uuid,
        type: data.type.name,
        value: value,
        unit: data.unit.name,
        timestamp: data.dateFrom,
        endDate: data.dateTo,
      );
    }).toList();
  }

  /// Temporäre Debug-Funktion, um gezielt Herzfrequenz-Daten abzurufen
  Future<void> debugPrintHeartRate() async {
    final types = [HealthDataType.HEART_RATE];
    final permissions = [HealthDataAccess.READ];

    try {
      // 1. Berechtigungen prüfen
      bool? hasPermissions = await _health.hasPermissions(
        types,
        permissions: permissions,
      );
      hasPermissions ??= false;

      // 2. Berechtigung anfordern, falls nicht vorhanden
      if (!hasPermissions) {
        debugPrint("DEBUG: Fordere Berechtigung für Herzfrequenz an...");
        bool authorized = await _health.requestAuthorization(
          types,
          permissions: permissions,
        );
        if (!authorized) {
          debugPrint("DEBUG: Berechtigung abgelehnt!");
          return;
        }
      }

      debugPrint(
        "DEBUG: Berechtigung erteilt. Hole Daten der letzten 7 Tage...",
      );

      // 3. Daten abrufen (Letzte 7 Tage)
      final now = DateTime.now();
      final lastWeek = now.subtract(const Duration(days: 7));

      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        types: types,
        startTime: lastWeek,
        endTime: now,
      );

      healthData = Health().removeDuplicates(healthData);

      // 4. Daten ausgeben
      debugPrint("DEBUG: === Herzfrequenz der letzten 7 Tage ===");
      if (healthData.isEmpty) {
        debugPrint("DEBUG: Keine Herzfrequenz-Daten gefunden.");
      } else {
        debugPrint("DEBUG: ${healthData.length} Datensätze gefunden.");
        for (var data in healthData.take(20)) {
          // Zeige nur die ersten 20 zur Übersicht
          double value = 0;
          if (data.value is NumericHealthValue) {
            value = (data.value as NumericHealthValue).numericValue.toDouble();
          }
          debugPrint(
            "DEBUG: ${data.dateFrom.toLocal()} - $value ${data.unit.name}",
          );
        }
      }
      debugPrint("DEBUG: =======================================");
    } catch (e) {
      debugPrint("DEBUG: Fehler beim Abrufen der Herfrequenz: $e");
    }
  }

  /// Temporäre Debug-Funktion, um gezielt Schlafdaten abzurufen
  Future<void> debugPrintSleepData() async {
    final types = [HealthDataType.SLEEP_SESSION];
    final permissions = [HealthDataAccess.READ];

    try {
      // 1. Berechtigungen prüfen
      bool? hasPermissions = await _health.hasPermissions(
        types,
        permissions: permissions,
      );
      hasPermissions ??= false;

      // 2. Berechtigung anfordern, falls nicht vorhanden
      if (!hasPermissions) {
        debugPrint("DEBUG: Fordere Berechtigung für Schlafdaten an...");
        bool authorized = await _health.requestAuthorization(
          types,
          permissions: permissions,
        );
        if (!authorized) {
          debugPrint("DEBUG: Berechtigung für Schlafdaten abgelehnt!");
          return;
        }
      }

      debugPrint(
        "DEBUG: Berechtigung erteilt. Hole Schlafdaten der letzten 7 Tage...",
      );

      // 3. Daten abrufen (Letzte 7 Tage)
      final now = DateTime.now();
      final lastWeek = now.subtract(const Duration(days: 7));

      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        types: types,
        startTime: lastWeek,
        endTime: now,
      );

      healthData = Health().removeDuplicates(healthData);

      // 4. Daten ausgeben
      debugPrint("DEBUG: === Schlafdaten der letzten 7 Tage ===");
      if (healthData.isEmpty) {
        debugPrint("DEBUG: Keine Schlafdaten gefunden.");
      } else {
        debugPrint("DEBUG: ${healthData.length} Schlaf-Datensätze gefunden.");
        for (var data in healthData.take(20)) {
          // Zeige nur die ersten 20 zur Übersicht
          String valueStr = data.value.toString();
          if (data.value is NumericHealthValue) {
            valueStr = (data.value as NumericHealthValue).numericValue
                .toString();
          }
          debugPrint(
            "DEBUG: Start: ${data.dateFrom.toLocal()} | Ende: ${data.dateTo.toLocal()} | Wert: $valueStr",
          );
        }
      }
      debugPrint("DEBUG: =======================================");
    } catch (e) {
      debugPrint("DEBUG: Fehler beim Abrufen der Schlafdaten: $e");
    }
  }

  /// Temporäre Funktion zum Testen der MealType-Ermittlung und Health-Speicherung (aktuell nur Debug-Print)
  Future<void> saveNutritionData(NutritionResult result) async {
    try {
      // 1. Platform-specific permissions
      List<HealthDataType> types;
      if (Platform.isAndroid) {
        // Android (Health Connect) requires the general NUTRITION type for writeMeal
        types = [HealthDataType.NUTRITION];
      } else {
        // iOS (HealthKit) is more granular; we request individual types for best grouping
        types = [
          HealthDataType.DIETARY_ENERGY_CONSUMED,
          HealthDataType.DIETARY_CARBS_CONSUMED,
          HealthDataType.DIETARY_FAT_SATURATED,
          HealthDataType.DIETARY_FATS_CONSUMED,
          HealthDataType.DIETARY_PROTEIN_CONSUMED,
          HealthDataType.DIETARY_FIBER,
          HealthDataType.DIETARY_SUGAR,
          HealthDataType.DIETARY_CALCIUM,
          HealthDataType.DIETARY_CHOLESTEROL,
          HealthDataType.DIETARY_IRON,
          HealthDataType.DIETARY_POTASSIUM,
          HealthDataType.DIETARY_VITAMIN_A,
          HealthDataType.DIETARY_THIAMIN,
          HealthDataType.DIETARY_RIBOFLAVIN,
          HealthDataType.DIETARY_NIACIN,
          HealthDataType.DIETARY_VITAMIN_B6,
          HealthDataType.DIETARY_VITAMIN_B12,
          HealthDataType.DIETARY_VITAMIN_C,
          HealthDataType.DIETARY_ZINC,
        ];
      }

      final permissions = List.filled(
        types.length,
        HealthDataAccess.READ_WRITE,
      );

      bool? hasPermissions = await _health.hasPermissions(
        types,
        permissions: permissions,
      );
      if (hasPermissions != true) {
        bool authorized = await _health.requestAuthorization(
          types,
          permissions: permissions,
        );
        if (!authorized) {
          debugPrint("DEBUG: Keine Schreibrechte für Nutrition.");
          return;
        }
      }

      // 2. Prepare Timestamps (Start MUST be before End)
      final now = DateTime.now();
      final startTime = now.subtract(const Duration(minutes: 1));
      final endTime = now;

      debugPrint("DEBUG: Speichere Mahlzeit '${result.name}' via writeMeal...");

      // 3. Helper for mg to g conversion
      // Health dietary data (except energy) is expected in GRAMS
      double toGrams(double? mgValue) => (mgValue ?? 0) / 1000.0;

      // 4. Write Meal Data
      // WORKAROUND: Das 'health' Package hat auf Android (Health Connect) einen Bug im Kotlin-Code,
      // bei dem 'active' und 'manual' intern vertauscht sind. Um in Health Connect 'manual' zu triggern,
      // müssen wir hier 'active' übergeben. Auf iOS verwenden wir ganz normal 'manual'.
      final recMethod = Platform.isAndroid
          ? RecordingMethod.active
          : RecordingMethod.manual;
      final success = await _health.writeMeal(
        mealType: MealType.SNACK, // Using SNACK instead of UNKNOWN
        recordingMethod: recMethod,
        startTime: startTime,
        endTime: endTime,
        name: result.name,
        caloriesConsumed: result.kcal ?? 0.0,
        carbohydrates: result.carbs ?? 0.0,
        protein: result.protein ?? 0.0,
        fatTotal: result.fat ?? 0.0,
        fatSaturated: result.saturatedFat,
        fiber: result.dietaryFiber,
        sugar: result.sugar,
        // Micronutrients & Minerals (Convert mg -> g)
        calcium: toGrams(result.calcium),
        cholesterol: toGrams(result.cholesterol),
        iron: toGrams(result.iron),
        potassium: toGrams(result.potassium),
        zinc: toGrams(result.zinc),
        vitaminA: toGrams(result.vitaminA),
        vitaminC: toGrams(result.vitaminC),
        vitaminD: toGrams(result.vitaminD),
        vitaminE: toGrams(result.vitaminE),
        vitaminK: toGrams(result.vitaminK),
        b6Pyridoxine: toGrams(result.vitaminB6),
        b12Cobalamin: toGrams(result.vitaminB12),
      );

      if (success) {
        debugPrint(
          "DEBUG: Mahlzeit '${result.name}' erfolgreich in Health Connect/HealthKit gespeichert.",
        );

        // --- Neu: Auslesen und Debug-Ausgabe des geschriebenen Eintrags ---
        debugPrint("DEBUG: Lese geschriebene Nutrition-Daten wieder aus...");
        try {
          // Lese die Daten im gleichen Zeitraum aus
          List<HealthDataPoint> savedData = await _health
              .getHealthDataFromTypes(
                types: types,
                startTime: startTime.subtract(const Duration(minutes: 1)),
                endTime: endTime.add(const Duration(minutes: 1)),
              );

          savedData = Health().removeDuplicates(savedData);

          if (savedData.isEmpty) {
            debugPrint(
              "DEBUG: Konnte die soeben gespeicherten Daten nicht wieder auslesen.",
            );
          } else {
            debugPrint("DEBUG: === Ausgelesene Nutrition-Daten ===");
            for (var data in savedData) {
              String valueStr = data.value.toString();
              if (data.value is NumericHealthValue) {
                valueStr = (data.value as NumericHealthValue).numericValue
                    .toString();
              } else if (data.value is NutritionHealthValue) {
                // Falls es sich über NUTRITION Datentyp um einen NutritionHealthValue handelt
                final nutrition = data.value as NutritionHealthValue;
                valueStr =
                    'Kalorien: ${nutrition.calories} kcal, Protein: ${nutrition.protein}g, Carbs: ${nutrition.carbs}g, Fett: ${nutrition.fat}g, MealType: ${nutrition.mealType}';
              }
              debugPrint(
                "DEBUG: Typ: ${data.type.name} | Start: ${data.dateFrom.toLocal()} | Wert: $valueStr | Raw: ${data.toString()}",
              );
            }
            debugPrint("DEBUG: ========================================");
          }
        } catch (e) {
          debugPrint("DEBUG: Fehler beim Auslesen der gespeicherten Daten: $e");
        }
        // ------------------------------------------------------------------
      } else {
        debugPrint(
          "DEBUG: health.writeMeal gab 'false' zurück für '${result.name}'.",
        );
      }
    } catch (e) {
      debugPrint("DEBUG: Fehler in saveNutritionData: $e");
    }
  }
}
