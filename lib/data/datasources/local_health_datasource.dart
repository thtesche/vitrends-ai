import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import '../../domain/entities/vital_data.dart';
import '../../domain/repositories/health_repository.dart';

class LocalHealthDataSource implements HealthRepository {
  final Health _health;

  LocalHealthDataSource() : _health = Health();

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
}
