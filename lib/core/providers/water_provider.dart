import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/vital_data.dart';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'heart_rate_provider.dart'; // To reuse healthDataSourceProvider

final waterProvider = FutureProvider<List<double>>((ref) async {
  final dataSource = ref.watch(healthDataSourceProvider);
  final now = DateTime.now();
  final startDate = now.subtract(const Duration(days: 7));

  try {
    final List<VitalData> allData = await dataSource.getVitalData(
      startDate,
      now,
      '',
      types: [HealthDataType.WATER],
    );

    // Group by day
    Map<String, double> dailyWater = {};
    for (var d in allData) {
      final dateKey =
          '${d.timestamp.year}-${d.timestamp.month.toString().padLeft(2, '0')}-${d.timestamp.day.toString().padLeft(2, '0')}';
      dailyWater[dateKey] = (dailyWater[dateKey] ?? 0.0) + d.value;
    }

    // Convert to sorted list of volumes (liters or ml depends on platform, usually ml in HealthConnect)
    final sortedKeys = dailyWater.keys.toList()..sort();
    List<double> trend = sortedKeys.map((k) => dailyWater[k]!).toList();

    if (trend.isEmpty) return [0.0, 0.0, 0.0];
    return trend;
  } catch (e) {
    debugPrint("Error fetching water data: $e");
    return [1.5, 2.0, 1.8, 2.2, 1.9, 2.1, 2.0]; // Mock for UI
  }
});
