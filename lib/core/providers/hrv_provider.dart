import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:flutter/foundation.dart';
import 'health_permission_provider.dart';
import 'heart_rate_provider.dart';

class HrvDataPoint {
  final double rmssd; // ms
  final DateTime date;

  HrvDataPoint({required this.rmssd, required this.date});
}

final hrvProvider = FutureProvider<List<HrvDataPoint>>((ref) async {
  final permissionState = ref.watch(healthPermissionProvider);
  if (permissionState.status == HealthPermissionStatus.denied) {
    return [];
  }

  final dataSource = ref.watch(healthDataSourceProvider);
  final now = DateTime.now();
  final startDate = now.subtract(const Duration(days: 30));

  try {
    final health = Health();
    final authorized = await health.requestAuthorization(
      [HealthDataType.HEART_RATE_VARIABILITY_RMSSD],
      permissions: [HealthDataAccess.READ],
    );
    if (!authorized) {
      debugPrint('[HRV Provider] Not authorized to read HRV.');
      return [];
    }

    final dataPoints = await health.getHealthDataFromTypes(
      startTime: startDate,
      endTime: now,
      types: [HealthDataType.HEART_RATE_VARIABILITY_RMSSD],
    );

    debugPrint('[HRV Provider] Got ${dataPoints.length} raw HRV entries.');

    // Group by calendar date, take the single value per day (or average if multiple)
    final Map<String, List<double>> dailyValues = {};
    for (final dp in dataPoints) {
      final val = (dp.value as NumericHealthValue).numericValue.toDouble();
      if (val <= 0) continue;
      final dateKey =
          '${dp.dateFrom.year}-${dp.dateFrom.month.toString().padLeft(2, '0')}-${dp.dateFrom.day.toString().padLeft(2, '0')}';
      dailyValues.putIfAbsent(dateKey, () => []).add(val);
    }

    final List<HrvDataPoint> result = [];
    final sortedKeys = dailyValues.keys.toList()..sort();
    for (final key in sortedKeys) {
      final values = dailyValues[key]!;
      final avg = values.reduce((a, b) => a + b) / values.length;
      final date = DateTime.parse(key);
      result.add(HrvDataPoint(rmssd: avg, date: date));
    }

    debugPrint('[HRV Provider] Returning ${result.length} daily HRV values.');
    return result;
  } catch (e) {
    if (e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    debugPrint('[HRV Provider] Error: $e');
    return [];
  }
});
