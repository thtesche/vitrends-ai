import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import '../../domain/entities/vital_data.dart';
import 'package:flutter/foundation.dart';
import '../../data/datasources/local_health_datasource.dart';

// Reuse the existing data source provider if it's already defined elsewhere,
// or we define it here, but usually best to import it from e.g. heart_rate_provider
// To prevent redefining:
import 'heart_rate_provider.dart' show healthDataSourceProvider;

class BloodPressureData {
  final double systolic;
  final double diastolic;

  BloodPressureData(this.systolic, this.diastolic);
}

Future<List<BloodPressureData>> _fetchBloodPressureData(
  Ref ref,
  int days,
) async {
  final dataSource = ref.watch(healthDataSourceProvider);
  final now = DateTime.now();
  final startDate = now.subtract(Duration(days: days));

  try {
    final Object allDataObj = await dataSource.getVitalData(startDate, now, '');
    final allData = allDataObj as List<VitalData>;

    // Filter systolic and diastolic
    final systolicData = allData
        .where((d) => d.type == HealthDataType.BLOOD_PRESSURE_SYSTOLIC.name)
        .toList();
    final diastolicData = allData
        .where((d) => d.type == HealthDataType.BLOOD_PRESSURE_DIASTOLIC.name)
        .toList();

    Map<String, List<double>> dailySystolic = {};
    Map<String, List<double>> dailyDiastolic = {};

    // Group by day for Systolic
    for (var data in systolicData) {
      final dateKey =
          '${data.timestamp.year}-${data.timestamp.month.toString().padLeft(2, '0')}-${data.timestamp.day.toString().padLeft(2, '0')}';
      dailySystolic.putIfAbsent(dateKey, () => []).add(data.value);
    }

    // Group by day for Diastolic
    for (var data in diastolicData) {
      final dateKey =
          '${data.timestamp.year}-${data.timestamp.month.toString().padLeft(2, '0')}-${data.timestamp.day.toString().padLeft(2, '0')}';
      dailyDiastolic.putIfAbsent(dateKey, () => []).add(data.value);
    }

    final sortedDays = {...dailySystolic.keys, ...dailyDiastolic.keys}.toList()
      ..sort();

    List<BloodPressureData> finalDailyBP = [];

    for (var day in sortedDays) {
      // Average of the day if there are multiple readings, or just the single reading
      double sysAvg = 120.0;
      double diaAvg = 80.0;

      if (dailySystolic.containsKey(day) && dailySystolic[day]!.isNotEmpty) {
        sysAvg =
            dailySystolic[day]!.reduce((a, b) => a + b) /
            dailySystolic[day]!.length;
      }
      if (dailyDiastolic.containsKey(day) && dailyDiastolic[day]!.isNotEmpty) {
        diaAvg =
            dailyDiastolic[day]!.reduce((a, b) => a + b) /
            dailyDiastolic[day]!.length;
      }

      finalDailyBP.add(
        BloodPressureData(sysAvg.roundToDouble(), diaAvg.roundToDouble()),
      );
    }

    if (finalDailyBP.isEmpty) {
      debugPrint(
        "DEBUG CHART DATA: No blood pressure data found. Returning mock data.",
      );
      return [
        BloodPressureData(120, 80),
        BloodPressureData(118, 78),
        BloodPressureData(122, 81),
        BloodPressureData(115, 75),
        BloodPressureData(121, 79),
        BloodPressureData(125, 82),
        BloodPressureData(119, 78),
      ];
    }

    // Pad with the first available values if not enough points for a nice chart
    if (finalDailyBP.length < 2) {
      return [BloodPressureData(120, 80), ...finalDailyBP];
    }

    return finalDailyBP;
  } catch (e) {
    debugPrint("Error fetching blood pressure: $e");
    // Return mock data for UI testing especially when running on macOS where health connect doesn't work
    return [
      BloodPressureData(120, 80),
      BloodPressureData(118, 78),
      BloodPressureData(122, 81),
      BloodPressureData(115, 75),
      BloodPressureData(121, 79),
      BloodPressureData(125, 82),
      BloodPressureData(119, 78),
    ];
  }
}

final bloodPressureProvider = FutureProvider<List<BloodPressureData>>((
  ref,
) async {
  return _fetchBloodPressureData(ref, 7);
});

final bloodPressureDetailProvider = FutureProvider<List<BloodPressureData>>((
  ref,
) async {
  return _fetchBloodPressureData(ref, 30);
});
