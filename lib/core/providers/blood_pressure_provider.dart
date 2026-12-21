import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';

import '../../domain/entities/vital_data.dart';

import 'package:flutter/foundation.dart';

// Reuse the existing data source provider if it's already defined elsewhere,
// or we define it here, but usually best to import it from e.g. heart_rate_provider
// To prevent redefining:
import 'health_permission_provider.dart';
import 'data_provenance.dart';
import 'heart_rate_provider.dart' show healthDataSourceProvider;

class BloodPressureData {
  final double systolic;
  final double diastolic;
  final DateTime timestamp;

  BloodPressureData(this.systolic, this.diastolic, this.timestamp);
}

Future<VitalDataResult<List<BloodPressureData>>> _fetchBloodPressureData(
  Ref ref,
  int days,
) async {
  final permissionState = ref.watch(healthPermissionProvider);
  if (permissionState.status == HealthPermissionStatus.denied) {
    return VitalDataResult.generated(_mockBloodPressureData(days));
  }

  final dataSource = ref.watch(healthDataSourceProvider);
  final now = DateTime.now();
  final startDate = now.subtract(Duration(days: days));

  try {
    final Object allDataObj = await dataSource.getVitalData(
      startDate,
      now,
      '',
      types: [
        HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
        HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
      ],
    );
    final allData = allDataObj as List<VitalData>;

    // Filter systolic and diastolic
    final systolicData = allData
        .where((d) => d.type == HealthDataType.BLOOD_PRESSURE_SYSTOLIC.name)
        .toList();
    final diastolicData = allData
        .where((d) => d.type == HealthDataType.BLOOD_PRESSURE_DIASTOLIC.name)
        .toList();

    Map<String, List<VitalData>> dailySystolic = {};
    Map<String, List<VitalData>> dailyDiastolic = {};

    // Group by day for Systolic
    for (var data in systolicData) {
      final dateKey =
          '${data.timestamp.year}-${data.timestamp.month.toString().padLeft(2, '0')}-${data.timestamp.day.toString().padLeft(2, '0')}';
      dailySystolic.putIfAbsent(dateKey, () => []).add(data);
    }

    // Group by day for Diastolic
    for (var data in diastolicData) {
      final dateKey =
          '${data.timestamp.year}-${data.timestamp.month.toString().padLeft(2, '0')}-${data.timestamp.day.toString().padLeft(2, '0')}';
      dailyDiastolic.putIfAbsent(dateKey, () => []).add(data);
    }

    final sortedDays = {...dailySystolic.keys, ...dailyDiastolic.keys}.toList()
      ..sort();

    List<BloodPressureData> finalDailyBP = [];

    for (var day in sortedDays) {
      double sysAvg = 120.0;
      double diaAvg = 80.0;
      DateTime timestamp = DateTime.parse(day);

      if (dailySystolic.containsKey(day) && dailySystolic[day]!.isNotEmpty) {
        sysAvg =
            dailySystolic[day]!.fold(0.0, (sum, e) => sum + e.value) /
            dailySystolic[day]!.length;
        timestamp = dailySystolic[day]!.last.timestamp;
      }
      if (dailyDiastolic.containsKey(day) && dailyDiastolic[day]!.isNotEmpty) {
        diaAvg =
            dailyDiastolic[day]!.fold(0.0, (sum, e) => sum + e.value) /
            dailyDiastolic[day]!.length;
        if (!dailySystolic.containsKey(day)) {
          timestamp = dailyDiastolic[day]!.last.timestamp;
        }
      }

      finalDailyBP.add(
        BloodPressureData(
          sysAvg.roundToDouble(),
          diaAvg.roundToDouble(),
          timestamp,
        ),
      );
    }

    if (finalDailyBP.isEmpty) {
      debugPrint(
        "DEBUG CHART DATA: No blood pressure data found. Returning mock data.",
      );
      return VitalDataResult.generated(
        List.generate(days, (i) {
          final date = now.subtract(Duration(days: days - 1 - i));
          return BloodPressureData(
            115.0 + math.Random().nextInt(15),
            75.0 + math.Random().nextInt(10),
            date,
          );
        }),
      );
    }

    return VitalDataResult.real(finalDailyBP);
  } catch (e) {
    debugPrint("Error fetching blood pressure: $e");
    if (e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    return VitalDataResult.generated(_mockBloodPressureData(days));
  }
}

List<BloodPressureData> _mockBloodPressureData(int days) {
  final now = DateTime.now();
  return List.generate(days, (i) {
    final date = now.subtract(Duration(days: days - 1 - i));
    return BloodPressureData(
      115.0 + math.Random().nextInt(15),
      75.0 + math.Random().nextInt(10),
      date,
    );
  });
}

final bloodPressureProvider =
    FutureProvider<VitalDataResult<List<BloodPressureData>>>((ref) async {
      return _fetchBloodPressureData(ref, 7);
    });

final bloodPressureDetailProvider =
    FutureProvider<VitalDataResult<List<BloodPressureData>>>((ref) async {
      return _fetchBloodPressureData(ref, 30);
    });
