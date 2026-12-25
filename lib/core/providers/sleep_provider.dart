import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:flutter/foundation.dart';

import 'health_permission_provider.dart';

/// One night of sleep aggregated from Health Connect sleep sessions.
class SleepNight {
  final DateTime start;
  final DateTime end;

  const SleepNight({required this.start, required this.end});

  Duration get duration => end.difference(start);

  double get durationHours => duration.inMinutes / 60.0;
}

final sleepProvider = FutureProvider<List<SleepNight>>((ref) async {
  final now = DateTime.now();
  final startDate = now.subtract(const Duration(days: 30));

  try {
    final health = Health();
    // Per-Type-Prüfung statt globalem Status: Health Connect vergibt
    // Berechtigungen einzeln, ein verweigertes Typ-Set darf den Schlaf-Zugriff
    // nicht blockieren. Bei fehlender Erlaubnis Consent-Dialog zeigen.
    var hasPermissions = await health.hasPermissions([
      HealthDataType.SLEEP_SESSION,
    ]);
    if (hasPermissions != true) {
      hasPermissions = await health.requestAuthorization(
        [HealthDataType.SLEEP_SESSION],
        permissions: [HealthDataAccess.READ],
      );
    }
    if (hasPermissions != true) {
      debugPrint('[Sleep Provider] No read permission for sleep sessions.');
      return [];
    }

    final records = await health.getHealthDataFromTypes(
      startTime: startDate,
      endTime: now,
      types: [HealthDataType.SLEEP_SESSION],
    );

    debugPrint('[Sleep Provider] Got ${records.length} sleep sessions.');

    // Group sessions by calendar day of their start (one entry per night,
    // naps on the same day are summed into that night).
    final Map<String, SleepNight> byNight = {};
    for (final record in records) {
      final start = record.dateFrom;
      final end = record.dateTo;
      if (!end.isAfter(start)) continue;

      final key =
          '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';
      final existing = byNight[key];
      if (existing == null) {
        byNight[key] = SleepNight(start: start, end: end);
      } else {
        // Keep the earliest start and the latest end of the day's sessions.
        byNight[key] = SleepNight(
          start: start.isBefore(existing.start) ? start : existing.start,
          end: end.isAfter(existing.end) ? end : existing.end,
        );
      }
    }

    final nights = byNight.values.toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    debugPrint('[Sleep Provider] Returning ${nights.length} sleep nights.');
    return nights;
  } catch (e) {
    if (e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    debugPrint('[Sleep Provider] Error: $e');
    return [];
  }
});
