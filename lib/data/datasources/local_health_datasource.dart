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
    String type,
  ) async {
    final types = [
      HealthDataType.STEPS,
      HealthDataType.HEART_RATE,
      HealthDataType.SLEEP_SESSION,
    ];

    final permissions = [
      HealthDataAccess.READ,
      HealthDataAccess.READ,
      HealthDataAccess.READ,
    ];

    bool? hasPermissions = await _health.hasPermissions(
      types,
      permissions: permissions,
    );
    hasPermissions ??= false;

    if (!hasPermissions) {
      bool authorized = await _health.requestAuthorization(
        types,
        permissions: permissions,
      );
      if (!authorized) {
        throw Exception("Keine Berechtigung für Health-Daten.");
      }
    }

    List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
      types: types,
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
      );
    }).toList();
  }
}
