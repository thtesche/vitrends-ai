import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:flutter/foundation.dart';
import 'heart_rate_provider.dart';
import 'settings_provider.dart';

class HealthSyncResult {
  final double? height;
  final double? weight;

  HealthSyncResult({this.height, this.weight});
}

final userProfileSyncProvider = Provider((ref) {
  final dataSource = ref.watch(healthDataSourceProvider);

  Future<HealthSyncResult> syncFromHealth() async {
    final now = DateTime.now();
    // Use a very distant start date to find the "latest ever" value
    final start = DateTime(now.year - 5);

    try {
      final vitalData = await dataSource.getVitalData(
        start,
        now,
        '',
        types: [HealthDataType.HEIGHT, HealthDataType.WEIGHT],
      );

      // Get the most recent height
      final heightData =
          vitalData.where((d) => d.type == HealthDataType.HEIGHT.name).toList()
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

      final double? latestHeight = heightData.isNotEmpty
          ? heightData.first.value
          : null;
      debugPrint("USER PROFILE SYNC: Found Height: $latestHeight");

      // Get the most recent weight
      final weightData =
          vitalData.where((d) => d.type == HealthDataType.WEIGHT.name).toList()
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

      final double? latestWeight = weightData.isNotEmpty
          ? weightData.first.value
          : null;
      debugPrint("USER PROFILE SYNC: Found Weight: $latestWeight");

      return HealthSyncResult(height: latestHeight, weight: latestWeight);
    } catch (e) {
      debugPrint("Error syncing user profile from health: $e");
      return HealthSyncResult();
    }
  }

  return syncFromHealth;
});
