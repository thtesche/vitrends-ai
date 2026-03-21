import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

final samsungHealthImportServiceProvider = Provider<SamsungHealthImportService>(
  (ref) {
    return SamsungHealthImportService();
  },
);

class SamsungHealthImportService {
  static const String _lastImportedTimeKey =
      'samsung_health_last_bp_import_time';
  final Health _health = Health();

  Future<String?> _getDefaultDownloadsPath() async {
    if (Platform.isAndroid) {
      // Standard Android download path
      return '/storage/emulated/0/Download/Samsung Health';
    }

    final downloadsDir = await getDownloadsDirectory();
    if (downloadsDir != null) {
      return '\${downloadsDir.path}/Samsung Health';
    }
    return null;
  }

  Future<void> importBloodPressureData(String? customPath) async {
    final rootPath = customPath ?? await _getDefaultDownloadsPath();
    if (rootPath == null) {
      debugPrint('Could not determine default Downloads directory.');
      return;
    }

    final rootDir = Directory(rootPath);
    if (!await rootDir.exists()) {
      debugPrint('Samsung Health directory does not exist at: $rootPath');
      return;
    }

    // 1. Request Health Connect permissions first
    final types = [
      HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
      HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
    ];
    final permissions = [
      HealthDataAccess.READ_WRITE,
      HealthDataAccess.READ_WRITE,
    ];

    bool authorized = await _health.requestAuthorization(
      types,
      permissions: permissions,
    );
    if (!authorized) {
      debugPrint('Health Connect authorization denied for Blood Pressure.');
      return;
    }

    // 2. Find all directories matching samsunghealth_*
    final List<Directory> samsungHealthDirs = [];

    await for (final entity in rootDir.list(followLinks: false)) {
      if (entity is Directory) {
        final name = entity.path.split('/').last;
        if (name.startsWith('samsunghealth_')) {
          samsungHealthDirs.add(entity);
        }
      }
    }

    if (samsungHealthDirs.isEmpty) {
      debugPrint('No samsunghealth_ directories found in $rootPath');
      return;
    }

    // Sort to find the one with the latest timestamp.
    samsungHealthDirs.sort((a, b) {
      final aName = a.path.split('/').last;
      final bName = b.path.split('/').last;

      final aParts = aName.split('_');
      final bParts = bName.split('_');

      final aTime = aParts.length > 2 ? (int.tryParse(aParts.last) ?? 0) : 0;
      final bTime = bParts.length > 2 ? (int.tryParse(bParts.last) ?? 0) : 0;

      return aTime.compareTo(bTime);
    });

    final latestDir = samsungHealthDirs.last;
    debugPrint('Using latest directory: ${latestDir.path}');

    // 3. Find the blood pressure CSV file
    File? bpFile;
    try {
      await for (var entity in latestDir.list(recursive: true)) {
        final path = entity.path;
        final name = path.split('/').last;

        if (entity is File &&
            (name.contains('health.blood_pressure') ||
                name.contains('shealth.blood_pressure')) &&
            name.endsWith('.csv')) {
          bpFile = entity;
          break;
        }
      }
    } catch (e) {
      debugPrint('Error listing directory ${latestDir.path}: $e');
    }

    if (bpFile == null) {
      debugPrint('Blood pressure CSV file not found in ${latestDir.path}');
      return;
    }

    debugPrint('Reading file: ${bpFile.path}');
    final lines = await bpFile.readAsLines();

    if (lines.length < 2) {
      debugPrint('File does not contain enough data.');
      return;
    }

    final headers = lines[1].split(',');
    final startTimeIdx = headers.indexOf(
      'com.samsung.health.blood_pressure.start_time',
    );
    final systolicIdx = headers.indexOf(
      'com.samsung.health.blood_pressure.systolic',
    );
    final diastolicIdx = headers.indexOf(
      'com.samsung.health.blood_pressure.diastolic',
    );

    if (startTimeIdx == -1 || systolicIdx == -1 || diastolicIdx == -1) {
      debugPrint('Could not find required columns.');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    String lastImportedTime = prefs.getString(_lastImportedTimeKey) ?? '';
    String newMaxTime = lastImportedTime;

    int newRecordsCount = 0;

    for (int i = 2; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) continue;

      final values = line.split(',');
      if (values.length > systolicIdx && values.length > diastolicIdx) {
        String startTimeStr = values[startTimeIdx];
        startTimeStr = startTimeStr.replaceAll('"', '').trim();

        if (lastImportedTime.isNotEmpty &&
            startTimeStr.compareTo(lastImportedTime) <= 0) {
          continue;
        }

        final systolic = double.tryParse(values[systolicIdx]);
        final diastolic = double.tryParse(values[diastolicIdx]);

        if (systolic == null || diastolic == null) continue;

        try {
          // Parse DateTime from "2026-01-12 13:56:06.289"
          final dateTime = DateTime.parse(startTimeStr);

          // Write to Health Connect using specialized API
          bool success = await _health.writeBloodPressure(
            systolic: systolic.toInt(),
            diastolic: diastolic.toInt(),
            startTime: dateTime,
            endTime: dateTime,
          );

          if (success) {
            debugPrint(
              'IMPORTED TO HEALTH CONNECT -> $startTimeStr | Systolic: $systolic | Diastolic: $diastolic',
            );
            newRecordsCount++;
            if (startTimeStr.compareTo(newMaxTime) > 0) {
              newMaxTime = startTimeStr;
            }
          } else {
            debugPrint(
              'Failed to write record for $startTimeStr to Health Connect.',
            );
          }
        } catch (e) {
          debugPrint('Error parsing or writing record for $startTimeStr: $e');
        }
      }
    }

    if (newRecordsCount > 0) {
      debugPrint(
        'Successfully imported $newRecordsCount new blood pressure records to Health Connect. (Max time: $newMaxTime)',
      );
      await prefs.setString(_lastImportedTimeKey, newMaxTime);
    } else {
      debugPrint('No new blood pressure records to import.');
    }
  }
}
