import 'package:health/health.dart';
import '../entities/vital_data.dart';

abstract class HealthRepository {
  Future<List<VitalData>> getVitalData(
    DateTime start,
    DateTime end,
    String type, {
    List<HealthDataType>? types,
  });
}
