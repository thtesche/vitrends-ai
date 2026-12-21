import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/vital_data.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import 'heart_rate_provider.dart';
import 'health_permission_provider.dart';

class BodyWeightData {
  final double value;
  final DateTime timestamp;

  BodyWeightData(this.value, this.timestamp);
}

Future<List<BodyWeightData>> _fetchBodyWeightData(Ref ref, int days) async {
  final dataSource = ref.watch(healthDataSourceProvider);
  final now = DateTime.now();
  final startDate = now.subtract(Duration(days: days));

  try {
    final List<VitalData> allData = await dataSource.getVitalData(
      startDate,
      now,
      '',
      types: [HealthDataType.WEIGHT],
    );

    // Filter weights and keep the last measurement of each day
    final weights = allData
        .where((d) => d.type == HealthDataType.WEIGHT.name)
        .toList();

    Map<String, BodyWeightData> dailyWeights = {};
    for (var d in weights) {
      final dateKey =
          '${d.timestamp.year}-${d.timestamp.month.toString().padLeft(2, '0')}-${d.timestamp.day.toString().padLeft(2, '0')}';
      final existing = dailyWeights[dateKey];
      if (existing == null || d.timestamp.isAfter(existing.timestamp)) {
        dailyWeights[dateKey] = BodyWeightData(d.value, d.timestamp);
      }
    }

    final sortedKeys = dailyWeights.keys.toList()..sort();
    return sortedKeys.map((k) => dailyWeights[k]!).toList();
  } catch (e) {
    debugPrint("Error fetching body weight data: $e");
    if (ref.mounted && e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    return _mockBodyWeightData(days);
  }
}

List<BodyWeightData> _mockBodyWeightData(int days) {
  final now = DateTime.now();
  final random = math.Random();
  return List.generate(days, (i) {
    final date = now.subtract(Duration(days: days - 1 - i));
    return BodyWeightData(
      75.0 + math.sin(i / 5) * 1.2 + random.nextDouble(),
      date,
    );
  });
}

/// 30-day weight trend for the details page.
final bodyWeightDetailProvider = FutureProvider<List<BodyWeightData>>((
  ref,
) async {
  final data = await _fetchBodyWeightData(ref, 30);
  if (data.isEmpty) return _mockBodyWeightData(30);
  return data;
});

/// 12-month weight trend (monthly average) for the details page.
final bodyWeightYearProvider = FutureProvider<List<BodyWeightData>>((
  ref,
) async {
  var daily = await _fetchBodyWeightData(ref, 365);
  if (daily.isEmpty) daily = _mockBodyWeightData(365);

  // Average per month from available measurements.
  final sums = <String, double>{};
  final counts = <String, int>{};
  for (final d in daily) {
    final monthKey =
        '${d.timestamp.year}-${d.timestamp.month.toString().padLeft(2, '0')}';
    sums[monthKey] = (sums[monthKey] ?? 0) + d.value;
    counts[monthKey] = (counts[monthKey] ?? 0) + 1;
  }

  // Build a full 12-month window. Months without measurements carry forward
  // the last known weight, so the chart always spans 12 months.
  final now = DateTime.now();
  final result = <BodyWeightData>[];
  double? lastValue;
  for (int i = 11; i >= 0; i--) {
    final monthStart = DateTime(now.year, now.month - i, 1);
    final monthKey =
        '${monthStart.year}-${monthStart.month.toString().padLeft(2, '0')}';
    if (sums.containsKey(monthKey)) {
      // Round monthly average to one decimal place.
      lastValue = double.parse(
        (sums[monthKey]! / counts[monthKey]!).toStringAsFixed(1),
      );
    }
    if (lastValue != null) {
      result.add(BodyWeightData(lastValue, monthStart));
    }
  }
  return result;
});

final bodyWeightProvider = FutureProvider<List<double>>((ref) async {
  final dataSource = ref.watch(healthDataSourceProvider);
  final now = DateTime.now();
  final startDate = now.subtract(
    const Duration(days: 30),
  ); // 30 days for body weight trend

  try {
    final List<VitalData> allData = await dataSource.getVitalData(
      startDate,
      now,
      '',
      types: [HealthDataType.WEIGHT],
    );

    // Filter weights
    final weights = allData
        .where((d) => d.type == HealthDataType.WEIGHT.name)
        .toList();

    // Map to daily values
    Map<String, double> dailyWeight = {};
    for (var d in weights) {
      final dateKey =
          '${d.timestamp.year}-${d.timestamp.month.toString().padLeft(2, '0')}-${d.timestamp.day.toString().padLeft(2, '0')}';
      dailyWeight[dateKey] = d.value;
    }

    final sortedKeys = dailyWeight.keys.toList()..sort();
    List<double> trend = sortedKeys.map((k) => dailyWeight[k]!).toList();

    if (trend.isEmpty) return [75.0, 74.8, 75.2]; // Mock for UI
    return trend;
  } catch (e) {
    debugPrint("Error fetching body weight data: $e");
    if (ref.mounted && e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    return [75.0, 74.8, 74.5, 74.2, 74.0, 73.8, 73.5]; // Mock
  }
});
