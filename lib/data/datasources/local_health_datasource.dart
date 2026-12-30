import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:health/health.dart';

import '../../domain/entities/vital_data.dart';
import '../../domain/repositories/health_repository.dart';
import '../../domain/models/nutrition_result.dart';
import '../../domain/entities/daily_nutrition.dart';
import '../../domain/entities/eaten_meal.dart';
import '../../core/utils/energy_units.dart';

class LocalHealthDataSource implements HealthRepository {
  final Health _health;
  static Future<void>? _authFuture;

  LocalHealthDataSource({Health? health}) : _health = health ?? Health();

  void _logOffset(String operation, DateTime dateTime) {
    if (kDebugMode) {
      final offset = dateTime.timeZoneOffset;
      final hours = offset.inHours.abs().toString().padLeft(2, '0');
      final minutes = (offset.inMinutes % 60).abs().toString().padLeft(2, '0');
      final sign = offset.isNegative ? '-' : '+';
      final formattedOffset = "$sign$hours:$minutes";

      debugPrint(
        "[HEALTH $operation] Local: ${dateTime.toIso8601String()} | "
        "UTC: ${dateTime.toUtc().toIso8601String()} | "
        "Offset: $formattedOffset",
      );
    }
  }

  Future<void> _ensurePermissions(
    List<HealthDataType> types,
    List<HealthDataAccess> permissions,
  ) async {
    // 1. Wait for any existing authorization request to complete
    while (_authFuture != null) {
      await _authFuture;
    }

    // 2. Check if permissions are already granted
    final hasPermissions = await _health.hasPermissions(
      types,
      permissions: permissions,
    );
    if (hasPermissions == true) return;

    // 3. Start a new authorization request
    final completer = Completer<void>();
    _authFuture = completer.future;

    try {
      final authorized = await _health.requestAuthorization(
        types,
        permissions: permissions,
      );
      if (!authorized) {
        throw Exception("Keine Berechtigung für Health-Daten.");
      }
    } catch (e) {
      debugPrint("HEALTH ERROR: $e");
      if (e.toString().contains('SecurityException')) {
        throw Exception(
          "Berechtigungsfehler (SecurityException). Bitte prüfe die Health Connect Einstellungen für 'andere Apps'.",
        );
      }
      rethrow;
    } finally {
      _authFuture = null;
      completer.complete();
    }
  }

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

    await _ensurePermissions(typesToFetch, permissions);

    _logOffset("READ (VITAL_DATA)", start);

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
      } else if (data.value is NutritionHealthValue) {
        final nv = data.value as NutritionHealthValue;
        if (data.type == HealthDataType.WATER) {
          value = nv.water ?? 0.0;
        }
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

  @override
  Future<List<DailyNutrition>> getDailyNutrition(
    DateTime start,
    DateTime end,
  ) async {
    // 1. Platform-specific types
    List<HealthDataType> types;
    if (Platform.isAndroid) {
      types = [HealthDataType.NUTRITION, HealthDataType.WATER];
    } else {
      types = [
        HealthDataType.DIETARY_ENERGY_CONSUMED,
        HealthDataType.DIETARY_CARBS_CONSUMED,
        HealthDataType.DIETARY_PROTEIN_CONSUMED,
        HealthDataType.DIETARY_FATS_CONSUMED,
        HealthDataType.DIETARY_MAGNESIUM,
        HealthDataType.DIETARY_CALCIUM,
        HealthDataType.DIETARY_VITAMIN_D,
        HealthDataType.WATER,
      ];
    }

    final permissions = List.filled(types.length, HealthDataAccess.READ);
    await _ensurePermissions(types, permissions);

    _logOffset("READ (DAILY_NUTRITION)", start);

    List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
      types: types,
      startTime: start,
      endTime: end,
    );

    healthData = Health().removeDuplicates(healthData);

    // Group by day
    final Map<String, DailyNutrition> dailyMap = {};

    String dateKey(DateTime dt) {
      final localDt = dt.toLocal();
      return "${localDt.year}-${localDt.month.toString().padLeft(2, '0')}-${localDt.day.toString().padLeft(2, '0')}";
    }

    for (
      var currentDay = start;
      currentDay.isBefore(end) || currentDay.isAtSameMomentAs(end);
      currentDay = currentDay.add(const Duration(days: 1))
    ) {
      final key = dateKey(currentDay);
      dailyMap[key] = DailyNutrition(
        date: DateTime(
          currentDay.toLocal().year,
          currentDay.toLocal().month,
          currentDay.toLocal().day,
        ),
      );
    }

    for (var data in healthData) {
      final key = dateKey(data.dateFrom);
      // Ensure the day exists, though our pre-fill should cover everything within range
      if (!dailyMap.containsKey(key)) {
        dailyMap[key] = DailyNutrition(
          date: DateTime(
            data.dateFrom.toLocal().year,
            data.dateFrom.toLocal().month,
            data.dateFrom.toLocal().day,
          ),
        );
      }

      var dn = dailyMap[key]!;

      if (Platform.isAndroid) {
        if (data.value is NutritionHealthValue) {
          final nv = data.value as NutritionHealthValue;
          dn = dn.copyWith(
            kcal: dn.kcal + (nv.calories ?? 0.0),
            carbs: dn.carbs + (nv.carbs ?? 0.0),
            protein: dn.protein + (nv.protein ?? 0.0),
            fat: dn.fat + (nv.fat ?? 0.0),
            magnesium:
                dn.magnesium +
                (nv.magnesium != null
                    ? nv.magnesium! * 1000.0
                    : 0.0), // g to mg
            calcium:
                dn.calcium +
                (nv.calcium != null ? nv.calcium! * 1000.0 : 0.0), // g to mg
            vitaminD:
                dn.vitaminD +
                (nv.vitaminD != null
                    ? nv.vitaminD! * 1000000.0
                    : 0.0), // g to µg
            water: dn.water + (nv.water ?? 0.0),
          );
        }
      } else {
        if (data.value is NumericHealthValue) {
          final val = (data.value as NumericHealthValue).numericValue
              .toDouble();
          switch (data.type) {
            case HealthDataType.DIETARY_ENERGY_CONSUMED:
              dn = dn.copyWith(kcal: dn.kcal + val);
              break;
            case HealthDataType.DIETARY_CARBS_CONSUMED:
              dn = dn.copyWith(
                carbs: dn.carbs + val,
              ); // Is usually in grams on iOS but need to verify
              break;
            case HealthDataType.DIETARY_PROTEIN_CONSUMED:
              dn = dn.copyWith(protein: dn.protein + val);
              break;
            case HealthDataType.DIETARY_FATS_CONSUMED:
              dn = dn.copyWith(fat: dn.fat + val);
              break;
            case HealthDataType.DIETARY_MAGNESIUM:
              dn = dn.copyWith(
                magnesium: dn.magnesium + (val * 1000.0),
              ); // g to mg
              break;
            case HealthDataType.DIETARY_CALCIUM:
              dn = dn.copyWith(calcium: dn.calcium + (val * 1000.0)); // g to mg
              break;
            case HealthDataType.DIETARY_VITAMIN_D:
              dn = dn.copyWith(
                vitaminD: dn.vitaminD + (val * 1000000.0),
              ); // g to µg
              break;
            case HealthDataType.WATER:
              dn = dn.copyWith(water: dn.water + val);
              break;
            default:
              break;
          }
        }
      }
      dailyMap[key] = dn;
    }

    final sortedKeys = dailyMap.keys.toList()..sort();
    return sortedKeys.map((k) => dailyMap[k]!).toList();
  }

  /// Temporäre Funktion zum Testen der MealType-Ermittlung und Health-Speicherung (aktuell nur Debug-Print)
  @override
  Future<void> saveNutritionData(
    NutritionResult result, {
    DateTime? date,
  }) async {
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
          HealthDataType.DIETARY_VITAMIN_D,
          HealthDataType.DIETARY_VITAMIN_E,
          HealthDataType.DIETARY_VITAMIN_K,
          HealthDataType.DIETARY_ZINC,
          HealthDataType.DIETARY_CAFFEINE,
          HealthDataType.DIETARY_PANTOTHENIC_ACID,
          HealthDataType.DIETARY_BIOTIN,
          HealthDataType.DIETARY_FOLATE,
          HealthDataType.DIETARY_MAGNESIUM,
          HealthDataType.DIETARY_MANGANESE,
          HealthDataType.DIETARY_PHOSPHORUS,
          HealthDataType.DIETARY_IODINE,
          HealthDataType.DIETARY_SELENIUM,
          HealthDataType.DIETARY_COPPER,
          HealthDataType.DIETARY_CHLORIDE,
          HealthDataType.DIETARY_CHROMIUM,
          HealthDataType.DIETARY_MOLYBDENUM,
          HealthDataType.DIETARY_FAT_MONOUNSATURATED,
          HealthDataType.DIETARY_FAT_POLYUNSATURATED,
          HealthDataType.DIETARY_SODIUM,
        ];
      }

      final permissions = List.filled(
        types.length,
        HealthDataAccess.READ_WRITE,
      );

      await _ensurePermissions(types, permissions);

      // 2. Prepare Timestamps (Start MUST be before End)
      final now = date ?? DateTime.now();
      final startTime = now.subtract(const Duration(minutes: 1));
      final endTime = now;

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

      _logOffset("WRITE (MEAL)", startTime);

      final success = await _health.writeMeal(
        mealType: MealType.SNACK, // Using SNACK instead of UNKNOWN
        recordingMethod: recMethod,
        startTime: startTime,
        endTime: endTime,
        name: result.name,
        caloriesConsumed: result.kcal,
        carbohydrates: result.carbs,
        protein: result.protein,
        fatTotal: result.fat,
        fatSaturated: result.saturatedFat,
        fiber: result.dietaryFiber,
        sugar: result.sugar,
        // Micronutrients & Minerals (Convert mg/µg -> g)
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
        b1Thiamin: toGrams(result.vitaminB1),
        b2Riboflavin: toGrams(result.vitaminB2),
        b3Niacin: toGrams(result.vitaminB3),
        b5PantothenicAcid: toGrams(result.vitaminB5),
        b6Pyridoxine: toGrams(result.vitaminB6),
        b7Biotin: (result.biotin ?? 0) / 1000000.0,
        b9Folate: (result.folate ?? 0) / 1000000.0,
        b12Cobalamin: toGrams(result.vitaminB12),
        caffeine: toGrams(result.caffeine),
        chloride: toGrams(result.chloride),
        chromium: (result.chromium ?? 0) / 1000000.0,
        copper: toGrams(result.copper),
        fatMonounsaturated: result.monounsaturatedFat,
        fatPolyunsaturated: result.polyunsaturatedFat,
        fatTransMonoenoic: result.transFat,
        fatUnsaturated: result.unsaturatedFat,
        iodine: (result.iodine ?? 0) / 1000000.0,
        magnesium: toGrams(result.magnesium),
        manganese: toGrams(result.manganese),
        molybdenum: (result.molybdenum ?? 0) / 1000000.0,
        phosphorus: toGrams(result.phosphorus),
        selenium: (result.selenium ?? 0) / 1000000.0,
        sodium: toGrams(result.sodium),
        water: toGrams(result.water),
      );

      if (success) {
        // Log removed
      } else {
        // Log removed
      }
    } catch (e) {
      // Error log removed
    }
  }

  @override
  Future<List<EatenMeal>> getEatenMeals(DateTime start, DateTime end) async {
    // Android: ein NUTRITION-Record pro Mahlzeit; iOS: einzelne Makro-Typen.
    final types = Platform.isAndroid
        ? [HealthDataType.NUTRITION]
        : [
            HealthDataType.DIETARY_ENERGY_CONSUMED,
            HealthDataType.DIETARY_CARBS_CONSUMED,
            HealthDataType.DIETARY_PROTEIN_CONSUMED,
            HealthDataType.DIETARY_FATS_CONSUMED,
          ];

    await _ensurePermissions(
      types,
      List.filled(types.length, HealthDataAccess.READ),
    );

    _logOffset("READ (EATEN_MEALS)", start);

    final points = await _health.getHealthDataFromTypes(
      types: types,
      startTime: start,
      endTime: end,
    );

    final meals = <EatenMeal>[];
    for (final point in points) {
      final value = point.value;
      if (value is NutritionHealthValue) {
        meals.add(
          EatenMeal(
            uuid: point.uuid,
            name: value.name ?? point.type.name,
            kcal: normalizeKcal(value.calories),
            protein: value.protein ?? 0.0,
            fat: value.fat ?? 0.0,
            carbs: value.carbs ?? 0.0,
            timestamp: point.dateFrom.toLocal(),
            recordType: point.type.name,
          ),
        );
      } else if (value is NumericHealthValue) {
        final num = value.numericValue.toDouble();
        // iOS-Leseartefakt: nur Kalorien und Makros haben Interesse.
        switch (point.type) {
          case HealthDataType.DIETARY_ENERGY_CONSUMED:
            meals.add(
              EatenMeal(
                uuid: point.uuid,
                name: point.type.name,
                kcal: normalizeKcal(num),
                protein: 0.0,
                fat: 0.0,
                carbs: 0.0,
                timestamp: point.dateFrom.toLocal(),
                recordType: point.type.name,
              ),
            );
          default:
            break;
        }
      }
    }

    meals.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return meals;
  }

  @override
  Future<bool> deleteHealthRecord(EatenMeal meal) async {
    final type = HealthDataType.values.firstWhere(
      (t) => t.name == meal.recordType,
      orElse: () => Platform.isAndroid
          ? HealthDataType.NUTRITION
          : HealthDataType.DIETARY_ENERGY_CONSUMED,
    );
    // Health Connect/HealthKit erlauben das Loeschen nur eigener Records.
    return await _health.deleteByUUID(uuid: meal.uuid, type: type);
  }

  @override
  Future<double> getLatestBMR() async {
    // Versuche zunächst nach einem spezifischen BMR-Eintrag (z.B. in Android Health Connect)
    List<HealthDataType> types = [];
    try {
      types = [
        HealthDataType.BASAL_ENERGY_BURNED,
      ]; // Oftmals fallback oder standard
    } catch (_) {}

    if (types.isEmpty) return 0.0;

    final permissions = [HealthDataAccess.READ];

    await _ensurePermissions(types, permissions);

    final now = DateTime.now();
    // BMR ändert sich kaum, wir suchen in den letzten 7 Tagen
    final start = now.subtract(const Duration(days: 7));

    List<HealthDataPoint> data;
    try {
      data = await _health.getHealthDataFromTypes(
        types: types,
        startTime: start,
        endTime: now,
      );
    } on Object catch (e) {
      // BMR ist optional: ohne Berechtigung/Daten einfach 0 zurückgeben,
      // der Aufrufer nutzt dann den 1800-kcal-Fallback. Kein
      // "Berechtigung fehlt"-Banner wegen eines optionalen Typs!
      debugPrint('getLatestBMR übersprungen: $e');
      return 0.0;
    }

    data = Health().removeDuplicates(data);
    if (data.isEmpty) return 0.0;

    // Wir holen uns den aktuellsten Wert.
    data.sort((a, b) => b.dateTo.compareTo(a.dateTo));
    final latest = data.first;

    if (latest.value is NumericHealthValue) {
      final val = (latest.value as NumericHealthValue).numericValue.toDouble();
      // Wenn der Wert extrem klein ist (z.B. inkrementelle kCal in HealthKit),
      // summieren wir die Werte der letzten 24 Stunden, um einen Tages-BMR zu schätzen.
      if (val < 500) {
        final last24h = now.subtract(const Duration(hours: 24));
        final recentData = data
            .where((d) => d.dateFrom.isAfter(last24h))
            .toList();
        double sum = 0.0;
        for (var point in recentData) {
          if (point.value is NumericHealthValue) {
            sum += (point.value as NumericHealthValue).numericValue.toDouble();
          }
        }
        return sum > 500 ? sum : 1800.0; // Fallback, falls Summe unglaubhaft
      }
      return val;
    }
    return 1800.0; // Sicherer Fallback
  }

  @override
  Future<double> getActiveEnergyBurnedToday() async {
    final types = [
      HealthDataType.ACTIVE_ENERGY_BURNED,
      // TOTAL_CALORIES_BURNED ist nur auf Android verfügbar (Health 14 Regression).
      if (Platform.isAndroid) HealthDataType.TOTAL_CALORIES_BURNED,
      if (!Platform.isAndroid) HealthDataType.BASAL_ENERGY_BURNED,
    ];
    final permissions = List.filled(types.length, HealthDataAccess.READ);

    await _ensurePermissions(types, permissions);

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day); // Heute 00:00

    List<HealthDataPoint> data = await _health.getHealthDataFromTypes(
      types: types,
      startTime: start,
      endTime: now,
    );

    data = Health().removeDuplicates(data);

    double totalActiveEnergy = 0.0;

    for (var point in data) {
      if (point.value is NumericHealthValue) {
        final val = (point.value as NumericHealthValue).numericValue.toDouble();
        if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED) {
          totalActiveEnergy += val;
        }
      }
    }

    if (totalActiveEnergy == 0.0) {
      // Fallback to step count
      final stepTypes = [HealthDataType.STEPS];
      bool? hasStepPerms = await _health.hasPermissions(
        stepTypes,
        permissions: [HealthDataAccess.READ],
      );
      if (hasStepPerms == true) {
        List<HealthDataPoint> stepData = await _health.getHealthDataFromTypes(
          types: stepTypes,
          startTime: start,
          endTime: now,
        );
        double totalSteps = 0.0;
        for (var point in Health().removeDuplicates(stepData)) {
          if (point.value is NumericHealthValue) {
            totalSteps += (point.value as NumericHealthValue).numericValue
                .toDouble();
          }
        }
        totalActiveEnergy = totalSteps * 0.04; // ~0.04 kcal per step
      }
    }

    return totalActiveEnergy;
  }

  @override
  Future<Map<DateTime, double>> getHistoricalActiveEnergyBurned(
    DateTime start,
    DateTime end,
  ) async {
    final types = [
      HealthDataType.ACTIVE_ENERGY_BURNED,
      // TOTAL_CALORIES_BURNED ist nur auf Android verfügbar (Health 14 Regression).
      if (Platform.isAndroid) HealthDataType.TOTAL_CALORIES_BURNED,
      if (!Platform.isAndroid) HealthDataType.BASAL_ENERGY_BURNED,
    ];
    final permissions = List.filled(types.length, HealthDataAccess.READ);

    await _ensurePermissions(types, permissions);

    List<HealthDataPoint> data = await _health.getHealthDataFromTypes(
      types: types,
      startTime: start,
      endTime: end,
    );

    data = Health().removeDuplicates(data);

    final Map<DateTime, double> dailyMap = {};
    final Map<DateTime, double> stepMap = {};

    // Initialize all days in range with 0.0
    for (
      var currentDay = start.copyWith(
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );
      currentDay.isBefore(end);
      currentDay = currentDay.add(const Duration(days: 1))
    ) {
      dailyMap[currentDay] = 0.0;
      stepMap[currentDay] = 0.0;
    }

    for (var point in data) {
      if (point.value is NumericHealthValue) {
        final val = (point.value as NumericHealthValue).numericValue.toDouble();

        if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED) {
          final localDate = point.dateFrom.toLocal();
          final dayKey = DateTime(
            localDate.year,
            localDate.month,
            localDate.day,
          );

          if (!dailyMap.containsKey(dayKey)) {
            dailyMap[dayKey] = 0.0;
          }
          dailyMap[dayKey] = dailyMap[dayKey]! + val;
        }
      }
    }

    // Checking if we have days with 0.0 active energy, and backfilling them with steps
    bool needsStepsFallback = dailyMap.values.any((val) => val == 0.0);
    if (needsStepsFallback) {
      final stepTypes = [HealthDataType.STEPS];
      bool? hasStepPerms = await _health.hasPermissions(
        stepTypes,
        permissions: [HealthDataAccess.READ],
      );

      if (hasStepPerms == true) {
        List<HealthDataPoint> stepData = await _health.getHealthDataFromTypes(
          types: stepTypes,
          startTime: start,
          endTime: end,
        );

        for (var point in Health().removeDuplicates(stepData)) {
          if (point.value is NumericHealthValue) {
            final val = (point.value as NumericHealthValue).numericValue
                .toDouble();
            final localDate = point.dateFrom.toLocal();
            final dayKey = DateTime(
              localDate.year,
              localDate.month,
              localDate.day,
            );

            if (stepMap.containsKey(dayKey)) {
              stepMap[dayKey] = stepMap[dayKey]! + val;
            }
          }
        }

        // Apply fallback calculation
        for (final dayKey in dailyMap.keys.toList()) {
          if (dailyMap[dayKey] == 0.0 && stepMap[dayKey]! > 0) {
            dailyMap[dayKey] = stepMap[dayKey]! * 0.04; // rough estimate
          }
        }
      }
    }

    return dailyMap;
  }

  @override
  Future<void> recordWaterIntake(double liters, {DateTime? date}) async {
    try {
      final types = [HealthDataType.WATER];
      final permissions = [HealthDataAccess.READ_WRITE];

      await _ensurePermissions(types, permissions);

      final now = date ?? DateTime.now();
      _logOffset("WRITE (WATER)", now);
      await _health.writeHealthData(
        value: liters,
        type: HealthDataType.WATER,
        startTime: now.subtract(const Duration(seconds: 1)),
        endTime: now,
      );
    } catch (e) {
      debugPrint("Error recording water intake: $e");
    }
  }

  @override
  Future<bool> hasHighIntensityWorkoutToday() async {
    try {
      final types = [
        HealthDataType.WORKOUT,
        HealthDataType.ACTIVE_ENERGY_BURNED,
      ];
      final permissions = [HealthDataAccess.READ, HealthDataAccess.READ];

      await _ensurePermissions(types, permissions);

      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);

      final data = await _health.getHealthDataFromTypes(
        types: types,
        startTime: start,
        endTime: now,
      );

      // Check 1: Any workout with duration > 30 minutes
      for (var point in data) {
        if (point.type == HealthDataType.WORKOUT) {
          final duration = point.dateTo.difference(point.dateFrom).inMinutes;
          if (duration >= 30) return true;
        }
      }

      // Check 2: High active energy (> 400 kcal)
      double totalActiveEnergy = 0.0;
      for (var point in Health().removeDuplicates(data)) {
        if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED &&
            point.value is NumericHealthValue) {
          totalActiveEnergy += (point.value as NumericHealthValue).numericValue
              .toDouble();
        }
      }

      if (totalActiveEnergy > 400) return true;

      return false;
    } catch (e) {
      debugPrint("Error checking workouts: $e");
      return false;
    }
  }
}
