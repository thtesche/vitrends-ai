import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:flutter/foundation.dart';

import 'health_permission_provider.dart';

/// Daily step counts (oldest first) over the last 7 days from Health Connect.
final stepsProvider = FutureProvider<List<int>>((ref) async {
  final now = DateTime.now();
  final start = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(const Duration(days: 6));

  try {
    final health = Health();
    // Per-Type-Prüfung statt globalem Status (Health Connect vergibt Rechte
    // einzeln); bei fehlender Erlaubnis Consent-Dialog zeigen.
    var hasPermissions = await health.hasPermissions([HealthDataType.STEPS]);
    if (hasPermissions != true) {
      hasPermissions = await health.requestAuthorization(
        [HealthDataType.STEPS],
        permissions: [HealthDataAccess.READ],
      );
    }
    if (hasPermissions != true) {
      debugPrint('[Steps Provider] No read permission for steps.');
      return [];
    }

    final records = await health.getHealthDataFromTypes(
      startTime: start,
      endTime: now,
      types: [HealthDataType.STEPS],
    );

    final Map<DateTime, double> dailySteps = {};
    for (final record in records) {
      if (record.value is! NumericHealthValue) continue;
      final day = DateTime(
        record.dateFrom.year,
        record.dateFrom.month,
        record.dateFrom.day,
      );
      dailySteps[day] =
          (dailySteps[day] ?? 0) +
          (record.value as NumericHealthValue).numericValue.toDouble();
    }

    // One entry per day in range; days without data count as 0 steps.
    final result = <int>[];
    for (int i = 0; i < 7; i++) {
      final day = start.add(Duration(days: i));
      result.add((dailySteps[day] ?? 0).round());
    }

    debugPrint('[Steps Provider] Returning $result steps per day.');
    return result;
  } catch (e) {
    if (e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    debugPrint('[Steps Provider] Error: $e');
    return [];
  }
});
