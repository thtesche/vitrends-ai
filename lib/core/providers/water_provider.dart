import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/vital_data.dart';
import '../services/hydration_calculator_service.dart';
import 'settings_provider.dart';
import 'nutrition_provider.dart';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import 'heart_rate_provider.dart'; // To reuse healthDataSourceProvider
import 'data_provenance.dart';
import 'health_permission_provider.dart';

final waterProvider = FutureProvider<VitalDataResult<List<double>>>((
  ref,
) async {
  final dataSource = ref.watch(healthDataSourceProvider);
  final now = DateTime.now();
  // Midnight 6 days ago (to get 7 full calendar days including today)
  final startDate = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(const Duration(days: 6));
  final endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);

  try {
    final List<VitalData> allData = await dataSource.getVitalData(
      startDate,
      endDate,
      '',
      types: [HealthDataType.WATER],
    );

    // Group by day - prefill 7 days to always have a point per day
    Map<String, double> dailyWater = {};
    for (int i = 0; i < 7; i++) {
      final day = startDate.add(Duration(days: i));
      final dateKey =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      dailyWater[dateKey] = 0.0;
    }

    for (var d in allData) {
      final dateKey =
          '${d.timestamp.year}-${d.timestamp.month.toString().padLeft(2, '0')}-${d.timestamp.day.toString().padLeft(2, '0')}';
      if (dailyWater.containsKey(dateKey)) {
        dailyWater[dateKey] = dailyWater[dateKey]! + d.value;
      }
    }

    // Convert to sorted list of volumes (liters or ml depends on platform, usually ml in HealthConnect)
    final sortedKeys = dailyWater.keys.toList()..sort();
    List<double> trend = sortedKeys.map((k) => dailyWater[k]!).toList();

    // All-zero prefill means no measurements at all, not real data.
    if (trend.every((v) => v == 0.0)) {
      return VitalDataResult.unavailable(trend);
    }
    return VitalDataResult.real(trend);
  } catch (e) {
    debugPrint("Error fetching water data: $e");
    if (e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    return VitalDataResult.generated([1.5, 2.0, 1.8, 2.2, 1.9, 2.1, 2.0]);
  }
});

final hydrationGoalProvider = FutureProvider<double>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  final nutritionData = await ref.watch(nutritionProvider.future);
  final healthSource = ref.watch(healthDataSourceProvider);

  // 1. Get current protein and 7-day average
  double currentProtein = 0.0;
  double avgProtein = 0.0;

  if (nutritionData.isNotEmpty) {
    currentProtein = nutritionData.last.protein;

    double totalProtein = 0;
    for (var day in nutritionData) {
      totalProtein += day.protein;
    }
    avgProtein = totalProtein / nutritionData.length;
  }

  // 2. Get active calories
  final activeCalories = await healthSource.getActiveEnergyBurnedToday();

  // 3. Calculate
  final service = HydrationCalculatorService();
  return service.calculateDynamicGoal(
    weight: settings.weight,
    currentProteinDaily: currentProtein,
    averageProtein7Days: avgProtein,
    activeCalories: activeCalories,
  );
});
