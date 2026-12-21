import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

final samsungHealthImportServiceProvider = Provider<SamsungHealthImportService>(
  (ref) {
    return SamsungHealthImportService();
  },
);

/// Outcome of one Samsung Health import run, for user feedback.
class SamsungImportResult {
  final int imported;
  final int skipped;
  final String? error;

  const SamsungImportResult({this.imported = 0, this.skipped = 0, this.error});

  bool get hasError => error != null;
}

/// One sleep session parsed from a Samsung Health export.
class SamsungSleepSession {
  final DateTime start;
  final DateTime end;
  final String id;
  final List<SleepSessionStage> stages;

  const SamsungSleepSession({
    required this.start,
    required this.end,
    required this.id,
    this.stages = const [],
  });
}

class SamsungHealthImportService {
  static const String _importedHrvDatesKey = 'samsung_hrv_imported_dates';
  static const String _importedSleepStartsKey = 'samsung_sleep_imported_starts';
  static const String _importedBpStartsKey = 'samsung_bp_imported_starts';

  /// Health Connect rate-limits writes ("API call quota exceeded").
  /// Writes are throttled with a base delay and retried with backoff so
  /// a bulk import of thousands of records does not lose data.
  static const Duration _writeDelay = Duration(milliseconds: 200);

  /// Runs [write], retrying up to 3 times with backoff on failure
  /// (quota errors surface only as `false` from the health plugin).
  Future<bool> _writeWithRetry(
    Future<bool> Function() write, {
    required String label,
  }) async {
    const delays = [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ];
    for (var attempt = 0; attempt <= delays.length; attempt++) {
      try {
        if (await write()) return true;
      } catch (e) {
        debugPrint('[IMPORT] $label attempt ${attempt + 1} threw: $e');
      }
      if (attempt < delays.length) {
        debugPrint(
          '[IMPORT] $label failed, retrying in ${delays[attempt].inSeconds}s…',
        );
        await Future.delayed(delays[attempt]);
      }
    }
    return false;
  }

  final Health _health = Health();

  void _logOffset(String operation, DateTime dateTime) {
    if (kDebugMode) {
      final offset = dateTime.timeZoneOffset;
      final hours = offset.inHours.abs().toString().padLeft(2, '0');
      final minutes = (offset.inMinutes % 60).abs().toString().padLeft(2, '0');
      final sign = offset.isNegative ? '-' : '+';
      final formattedOffset = "$sign$hours:$minutes";

      debugPrint(
        "[SAMSUNG IMPORT $operation] Local: ${dateTime.toIso8601String()} | "
        "UTC: ${dateTime.toUtc().toIso8601String()} | "
        "Offset: $formattedOffset",
      );
    }
  }

  /// Samsung Health export timestamps are UTC without a 'Z' suffix.
  static DateTime? parseSamsungUtc(String raw) {
    final value = raw.replaceAll('"', '').trim();
    if (value.isEmpty) return null;
    try {
      return DateTime.parse(value.endsWith('Z') ? value : '${value}Z')
          .toLocal();
    } catch (_) {
      return null;
    }
  }

  /// Parses `com.samsung.shealth.sleep.*.csv` (header on line index 1).
  /// Sessions shorter than 15 minutes are dropped as artifacts.
  static List<SamsungSleepSession> parseSleepCsv(List<String> lines) {
    if (lines.length < 3) return const [];
    final headers = lines[1].split(',');
    final startIdx = headers.indexOf('com.samsung.health.sleep.start_time');
    final endIdx = headers.indexOf('com.samsung.health.sleep.end_time');
    final idIdx = headers.indexOf('com.samsung.health.sleep.datauuid');
    if (startIdx == -1 || endIdx == -1) return const [];

    final sessions = <SamsungSleepSession>[];
    for (var i = 2; i < lines.length; i++) {
      final values = lines[i].split(',');
      if (values.length <= startIdx || values.length <= endIdx) continue;
      final start = parseSamsungUtc(values[startIdx]);
      final end = parseSamsungUtc(values[endIdx]);
      if (start == null || end == null || !end.isAfter(start)) continue;
      if (end.difference(start) < const Duration(minutes: 15)) continue;
      sessions.add(
        SamsungSleepSession(
          start: start,
          end: end,
          id: idIdx < values.length ? values[idIdx].trim() : '',
        ),
      );
    }
    return sessions;
  }

  /// Parses `com.samsung.health.sleep_stage.*.csv` into stages grouped by
  /// sleep_id. Samsung stage codes: 40001 awake, 40002 light,
  /// 40003 deep, 40004 REM.
  static Map<String, List<SleepSessionStage>> parseSleepStageCsv(
    List<String> lines,
  ) {
    if (lines.length < 3) return const {};
    final headers = lines[1].split(',');
    final startIdx = headers.indexOf('start_time');
    final endIdx = headers.indexOf('end_time');
    final idIdx = headers.indexOf('sleep_id');
    final stageIdx = headers.indexOf('stage');
    if (startIdx == -1 || endIdx == -1 || idIdx == -1 || stageIdx == -1) {
      return const {};
    }

    const stageTypes = {
      '40001': HealthDataType.SLEEP_AWAKE,
      '40002': HealthDataType.SLEEP_LIGHT,
      '40003': HealthDataType.SLEEP_DEEP,
      '40004': HealthDataType.SLEEP_REM,
    };

    final byId = <String, List<SleepSessionStage>>{};
    for (var i = 2; i < lines.length; i++) {
      final values = lines[i].split(',');
      if (values.length <= stageIdx) continue;
      final type = stageTypes[values[stageIdx].trim()];
      final start = parseSamsungUtc(values[startIdx]);
      final end = parseSamsungUtc(values[endIdx]);
      if (type == null || start == null || end == null || !end.isAfter(start)) {
        continue;
      }
      byId
          .putIfAbsent(values[idIdx].trim(), () => [])
          .add(SleepSessionStage(type: type, startTime: start, endTime: end));
    }

    // Sort and drop overlapping stages (Health Connect requires sorted,
    // non-overlapping stages inside the session).
    for (final stages in byId.values) {
      stages.sort((a, b) => a.startTime.compareTo(b.startTime));
      final cleaned = <SleepSessionStage>[];
      for (final stage in stages) {
        if (cleaned.isEmpty ||
            !stage.startTime.isBefore(cleaned.last.endTime)) {
          cleaned.add(stage);
        }
      }
      stages
        ..clear()
        ..addAll(cleaned);
    }
    return byId;
  }

  /// Stages of [session] clipped to the session bounds.
  static List<SleepSessionStage> stagesForSession(
    SamsungSleepSession session,
    Map<String, List<SleepSessionStage>> stagesById,
  ) {
    final stages = stagesById[session.id] ?? const [];
    return stages
        .where(
          (s) =>
              !s.startTime.isBefore(session.start) &&
              !s.endTime.isAfter(session.end),
        )
        .toList();
  }

  /// Finds the newest `samsunghealth_*` export directory in [rootDir].
  static Future<Directory?> findLatestExportDir(Directory rootDir) async {
    final dirs = <Directory>[];
    await for (final entity in rootDir.list(followLinks: false)) {
      if (entity is Directory &&
          entity.path.split('/').last.startsWith('samsunghealth_')) {
        dirs.add(entity);
      }
    }
    if (dirs.isEmpty) return null;
    dirs.sort((a, b) {
      final aParts = a.path.split('/').last.split('_');
      final bParts = b.path.split('/').last.split('_');
      final aTime = aParts.length > 2 ? (int.tryParse(aParts.last) ?? 0) : 0;
      final bTime = bParts.length > 2 ? (int.tryParse(bParts.last) ?? 0) : 0;
      return aTime.compareTo(bTime);
    });
    return dirs.last;
  }

  /// Whether the app may read arbitrary files under /storage/emulated/0
  /// (Android 11+ "All files access"). Without it, directory listings of
  /// the Samsung Health export silently yield no files.
  static Future<bool> hasAllFilesAccess() async {
    if (!Platform.isAndroid) return true;
    return Permission.manageExternalStorage.isGranted;
  }

  /// Opens the system settings page where "All files access" can be
  /// granted. Returns once the settings page has been opened; the user
  /// must enable the toggle and retry the import.
  static Future<void> requestAllFilesAccess() async {
    if (!Platform.isAndroid) return;
    await Permission.manageExternalStorage.request();
  }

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

  Future<SamsungImportResult> importBloodPressureData(
    String? customPath,
  ) async {
    final rootPath = customPath ?? await _getDefaultDownloadsPath();
    if (rootPath == null) {
      debugPrint('Could not determine default Downloads directory.');
      return const SamsungImportResult(
        error: 'Downloads-Ordner nicht gefunden.',
      );
    }

    final rootDir = Directory(rootPath);
    if (!await rootDir.exists()) {
      debugPrint('Samsung Health directory does not exist at: $rootPath');
      return SamsungImportResult(error: 'Ordner nicht gefunden: $rootPath');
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
      return const SamsungImportResult(
        error: 'Berechtigung für Blutdruck verweigert.',
      );
    }

    // 2. Find the newest samsunghealth_* export directory.
    final latestDir = await findLatestExportDir(rootDir);
    if (latestDir == null) {
      debugPrint('No samsunghealth_ directories found in $rootPath');
      return const SamsungImportResult(
        error: 'Kein Samsung-Health-Export gefunden.',
      );
    }
    debugPrint('Using latest directory: ${latestDir.path}');

    // 3. Find the blood pressure CSV file (CSVs live at the top level of
    //    the export; a recursive scan over the whole export is slow).
    File? bpFile;
    int listedEntries = 0;
    try {
      await for (var entity in latestDir.list(recursive: false)) {
        listedEntries++;
        final name = entity.path.split('/').last;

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
    debugPrint('Listed $listedEntries entries in ${latestDir.path}.');

    if (bpFile == null) {
      debugPrint('Blood pressure CSV file not found in ${latestDir.path}');
      return const SamsungImportResult(error: 'Blutdruck-CSV nicht gefunden.');
    }

    debugPrint('Reading file: ${bpFile.path}');
    final lines = await bpFile.readAsLines();

    if (lines.length < 2) {
      debugPrint('File does not contain enough data.');
      return const SamsungImportResult(
        error: 'Blutdruck-CSV enthält keine Daten.',
      );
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
      return const SamsungImportResult(error: 'Blutdruck-CSV: Spalten fehlen.');
    }

    final prefs = await SharedPreferences.getInstance();
    // Set-based dedup (not a time watermark): a failed write must be
    // retried on the next run even if later records succeeded.
    final importedStarts = (prefs.getStringList(_importedBpStartsKey) ?? [])
        .toSet();
    debugPrint(
      'Starting BP import. ${importedStarts.length} records already imported.',
    );

    int newRecordsCount = 0;
    int skippedRecordsCount = 0;

    for (int i = 2; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) continue;

      final values = line.split(',');
      if (values.length > systolicIdx && values.length > diastolicIdx) {
        String startTimeStr = values[startTimeIdx];
        startTimeStr = startTimeStr.replaceAll('"', '').trim();

        if (importedStarts.contains(startTimeStr)) {
          skippedRecordsCount++;
          continue;
        }

        final systolic = double.tryParse(values[systolicIdx]);
        final diastolic = double.tryParse(values[diastolicIdx]);

        if (systolic == null || diastolic == null) continue;

        try {
          // Parse DateTime from "2026-01-12 13:56:06.289"
          // Samsung Health CSV exports start_time in UTC format but without 'Z'
          final parsedDate = DateTime.parse(
            startTimeStr.endsWith("Z") ? startTimeStr : "${startTimeStr}Z",
          );
          final dateTime = parsedDate.toLocal();

          _logOffset("WRITE (BP)", dateTime);

          // Write to Health Connect using specialized API
          final success = await _writeWithRetry(
            () => _health.writeBloodPressure(
              systolic: systolic.toInt(),
              diastolic: diastolic.toInt(),
              startTime: dateTime,
              endTime: dateTime,
            ),
            label: 'BP $startTimeStr',
          );

          if (success) {
            debugPrint(
              'IMPORTED TO HEALTH CONNECT -> $startTimeStr | Systolic: $systolic | Diastolic: $diastolic',
            );
            importedStarts.add(startTimeStr);
            newRecordsCount++;
          } else {
            debugPrint(
              'Failed to write record for $startTimeStr to Health Connect.',
            );
          }
        } catch (e) {
          debugPrint('Error parsing or writing record for $startTimeStr: $e');
        }
        await Future.delayed(_writeDelay);
      }
    }

    await prefs.setStringList(_importedBpStartsKey, importedStarts.toList());
    if (newRecordsCount > 0) {
      debugPrint(
        'Successfully imported $newRecordsCount new blood pressure records to Health Connect.',
      );
    } else {
      debugPrint('No new blood pressure records to import.');
    }
    return SamsungImportResult(
      imported: newRecordsCount,
      skipped: skippedRecordsCount,
    );
  }

  /// Imports sleep sessions (with stages) from the Samsung Health export
  /// into Health Connect. Must run before [importHrvData], which aggregates
  /// HRV per sleep session found in Health Connect.
  Future<SamsungImportResult> importSleepData(String? customPath) async {
    final rootPath = customPath ?? await _getDefaultDownloadsPath();
    if (rootPath == null) {
      debugPrint('[SLEEP] Could not determine Samsung Health directory.');
      return const SamsungImportResult(
        error: 'Downloads-Ordner nicht gefunden.',
      );
    }

    final rootDir = Directory(rootPath);
    if (!await rootDir.exists()) {
      debugPrint('[SLEEP] Samsung Health directory not found: $rootPath');
      return SamsungImportResult(error: 'Ordner nicht gefunden: $rootPath');
    }

    final latestDir = await findLatestExportDir(rootDir);
    if (latestDir == null) {
      debugPrint('[SLEEP] No samsunghealth_ directories found.');
      return const SamsungImportResult(
        error: 'Kein Samsung-Health-Export gefunden.',
      );
    }
    debugPrint('[SLEEP] Using directory: ${latestDir.path}');

    File? sleepFile;
    File? stageFile;
    int listedEntries = 0;
    try {
      await for (final entity in latestDir.list(recursive: false)) {
        listedEntries++;
        if (entity is! File) continue;
        final name = entity.path.split('/').last;
        if (name.startsWith('com.samsung.shealth.sleep.') &&
            name.endsWith('.csv')) {
          sleepFile ??= entity;
        } else if (name.contains('com.samsung.health.sleep_stage') &&
            name.endsWith('.csv')) {
          stageFile ??= entity;
        }
      }
    } catch (e) {
      debugPrint('[SLEEP] Error listing directory ${latestDir.path}: $e');
    }
    debugPrint('[SLEEP] Listed $listedEntries entries in ${latestDir.path}.');

    if (sleepFile == null) {
      debugPrint('[SLEEP] Sleep CSV file not found in ${latestDir.path}');
      return const SamsungImportResult(error: 'Schlaf-CSV nicht gefunden.');
    }

    final sessions = parseSleepCsv(await sleepFile.readAsLines());
    debugPrint('[SLEEP] Parsed ${sessions.length} sleep sessions from CSV.');
    if (sessions.isEmpty) {
      return const SamsungImportResult(
        error: 'Schlaf-CSV enthält keine gültigen Sessions.',
      );
    }

    final stagesById = stageFile == null
        ? const <String, List<SleepSessionStage>>{}
        : parseSleepStageCsv(await stageFile.readAsLines());
    debugPrint('[SLEEP] Parsed stages for ${stagesById.length} sessions.');

    final authorized = await _health.requestAuthorization(
      [HealthDataType.SLEEP_SESSION, HealthDataType.SLEEP_ASLEEP],
      permissions: [HealthDataAccess.READ_WRITE, HealthDataAccess.READ_WRITE],
    );
    if (!authorized) {
      debugPrint('[SLEEP] Health Connect authorization denied for sleep.');
      return const SamsungImportResult(
        error: 'Berechtigung für Schlaf-Sessions verweigert.',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final importedStarts = (prefs.getStringList(_importedSleepStartsKey) ?? [])
        .toSet();

    int importedCount = 0;
    int skippedCount = 0;
    // Newest first: the dashboard shows recent nights sooner if the
    // user stops the import early.
    final orderedSessions = [...sessions]
      ..sort((a, b) => b.start.compareTo(a.start));
    for (final session in orderedSessions) {
      final startKey = session.start.toIso8601String();
      if (importedStarts.contains(startKey)) {
        skippedCount++;
        continue;
      }
      final success = await _writeWithRetry(
        () => _health.writeSleepSession(
          startTime: session.start,
          endTime: session.end,
          stages: stagesForSession(session, stagesById),
        ),
        label: 'SLEEP $startKey',
      );
      if (success) {
        importedStarts.add(startKey);
        importedCount++;
      } else {
        debugPrint('[SLEEP] Failed to write session $startKey.');
      }
      await Future.delayed(_writeDelay);
    }

    await prefs.setStringList(_importedSleepStartsKey, importedStarts.toList());
    debugPrint(
      '[SLEEP] Import complete. $importedCount new sleep sessions written.',
    );
    return SamsungImportResult(imported: importedCount, skipped: skippedCount);
  }

  /// Imports HRV data (RMSSD averaged per sleep session) from Samsung Health export
  /// into Health Connect as HEART_RATE_VARIABILITY_SDNN.
  Future<SamsungImportResult> importHrvData(String? customPath) async {
    final rootPath = customPath ?? await _getDefaultDownloadsPath();
    if (rootPath == null) {
      debugPrint('[HRV] Could not determine Samsung Health directory.');
      return const SamsungImportResult(
        error: 'Downloads-Ordner nicht gefunden.',
      );
    }

    final rootDir = Directory(rootPath);
    if (!await rootDir.exists()) {
      debugPrint('[HRV] Samsung Health directory not found: $rootPath');
      return SamsungImportResult(error: 'Ordner nicht gefunden: $rootPath');
    }

    // Find latest samsunghealth_ export directory
    final latestDir = await findLatestExportDir(rootDir);
    if (latestDir == null) {
      debugPrint('[HRV] No samsunghealth_ directories found.');
      return const SamsungImportResult(
        error: 'Kein Samsung-Health-Export gefunden.',
      );
    }
    debugPrint('[HRV] Using directory: ${latestDir.path}');

    // 1. Find the HRV CSV file
    File? hrvCsvFile;
    int listedEntries = 0;
    try {
      await for (final entity in latestDir.list(recursive: false)) {
        listedEntries++;
        if (entity is File) {
          final name = entity.path.split('/').last;
          if (name.contains('com.samsung.health.hrv') &&
              name.endsWith('.csv')) {
            hrvCsvFile = entity;
            break;
          }
        }
      }
    } catch (e) {
      debugPrint('[HRV] Error listing directory ${latestDir.path}: $e');
    }
    debugPrint('[HRV] Listed $listedEntries entries in ${latestDir.path}.');

    if (hrvCsvFile == null) {
      debugPrint('[HRV] HRV CSV file not found in ${latestDir.path}');
      return const SamsungImportResult(error: 'HRV-CSV nicht gefunden.');
    }

    debugPrint('[HRV] Reading CSV: ${hrvCsvFile.path}');
    final lines = await hrvCsvFile.readAsLines();
    if (lines.length < 3) {
      debugPrint('[HRV] CSV has insufficient data.');
      return const SamsungImportResult(error: 'HRV-CSV enthält keine Daten.');
    }

    // 2. Parse CSV header (row index 1) and build hourly HRV map
    // Columns: create_sh_ver, start_time, custom, binning_data, ..., end_time, datauuid
    final headers = lines[1].split(',');
    final startTimeIdx = headers.indexOf('start_time');
    final binningDataIdx = headers.indexOf('binning_data');
    final endTimeIdx = headers.indexOf('end_time');

    if (startTimeIdx == -1 || binningDataIdx == -1 || endTimeIdx == -1) {
      debugPrint('[HRV] CSV missing required columns. Headers: $headers');
      return const SamsungImportResult(error: 'HRV-CSV: Spalten fehlen.');
    }

    // Map of hourly start -> {binningFile, start, end}
    final List<Map<String, dynamic>> hourlyEntries = [];
    for (int i = 2; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      final values = line.split(',');
      if (values.length <= binningDataIdx) continue;

      final startStr = values[startTimeIdx].trim();
      final binFile = values[binningDataIdx].trim();
      final endStr = endTimeIdx < values.length
          ? values[endTimeIdx].trim()
          : '';

      if (startStr.isEmpty || binFile.isEmpty) continue;

      try {
        // times in CSV are like "2024-12-02 19:00:00.000" (Samsung exports as UTC)
        final parsedStart = DateTime.parse(
          startStr.endsWith("Z") ? startStr : "${startStr}Z",
        );
        final start = parsedStart.toLocal();

        final end = endStr.isNotEmpty
            ? DateTime.parse(endStr.endsWith("Z") ? endStr : "${endStr}Z")
                  .toLocal()
            : start.add(const Duration(hours: 1));

        hourlyEntries.add({'start': start, 'end': end, 'binFile': binFile});
      } catch (_) {
        continue;
      }
    }

    debugPrint(
      '[HRV] Parsed ${hourlyEntries.length} hourly HRV entries from CSV.',
    );

    if (hourlyEntries.isEmpty) {
      return const SamsungImportResult(error: 'Keine HRV-Einträge gefunden.');
    }

    // 3. Authorize: reading sleep sessions (required) and writing HRV (best-effort)
    final sleepAuthorized = await _health.requestAuthorization(
      [HealthDataType.SLEEP_SESSION],
      permissions: [HealthDataAccess.READ],
    );
    if (!sleepAuthorized) {
      debugPrint(
        '[HRV] Health Connect authorization denied for SLEEP_SESSION.',
      );
      return const SamsungImportResult(
        error: 'Berechtigung für Schlaf-Sessions verweigert.',
      );
    }

    // HRV write permission is best-effort – some Health Connect versions may not support it
    bool hrvWriteAuthorized = false;
    try {
      hrvWriteAuthorized = await _health.requestAuthorization(
        [HealthDataType.HEART_RATE_VARIABILITY_RMSSD],
        permissions: [HealthDataAccess.READ_WRITE],
      );
    } catch (e) {
      debugPrint(
        '[HRV] HEART_RATE_VARIABILITY_SDNN not supported by HC on this device: $e',
      );
    }
    if (!hrvWriteAuthorized) {
      debugPrint(
        '[HRV] HRV write permission not granted – will attempt write anyway.',
      );
    }

    final earliest = hourlyEntries
        .map((e) => e['start'] as DateTime)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final now = DateTime.now();

    final sleepData = await _health.getHealthDataFromTypes(
      startTime: earliest.subtract(const Duration(days: 1)),
      endTime: now,
      types: [HealthDataType.SLEEP_SESSION],
    );

    debugPrint(
      '[HRV] Found ${sleepData.length} sleep sessions in Health Connect.',
    );
    if (sleepData.isEmpty) {
      // HRV is aggregated per sleep session, so without sessions in
      // Health Connect there is nothing to match against. Import sleep
      // data first (importSleepData) so sessions exist.
      return const SamsungImportResult(
        error: 'Keine Schlaf-Sessions in Health Connect – zuerst Schlaf importieren.',
      );
    }

    // 4. Load already-imported HRV dates to skip duplicates
    final prefs = await SharedPreferences.getInstance();
    final importedDates = prefs.getStringList(_importedHrvDatesKey) ?? [];
    final Set<String> importedSet = importedDates.toSet();

    int importedCount = 0;

    // 5. Process each sleep session
    for (final sleepEntry in sleepData) {
      final sleepStart = sleepEntry.dateFrom;
      final sleepEnd = sleepEntry.dateTo;

      // Key = date of wake-up (sleep end)
      final dateKey =
          '${sleepEnd.year}-${sleepEnd.month.toString().padLeft(2, '0')}-${sleepEnd.day.toString().padLeft(2, '0')}';

      if (importedSet.contains(dateKey)) {
        debugPrint('[HRV] Skipping $dateKey – already imported.');
        continue;
      }

      // Find all hourly HRV entries that overlap with this sleep session
      final relevantEntries = hourlyEntries.where((entry) {
        final entryStart = entry['start'] as DateTime;
        final entryEnd = entry['end'] as DateTime;
        return entryStart.isBefore(sleepEnd) && entryEnd.isAfter(sleepStart);
      }).toList();

      if (relevantEntries.isEmpty) {
        debugPrint(
          '[HRV] No HRV data found for sleep session ending $dateKey.',
        );
        continue;
      }

      // 6. For each relevant hourly entry, read JSON and collect all raw RMSSD values
      final List<double> allRmssdValues = [];
      final jsonBaseDir = '${latestDir.path}/jsons/com.samsung.health.hrv';

      for (final entry in relevantEntries) {
        final binFile = entry['binFile'] as String;
        if (binFile.isEmpty) continue;

        final firstChar = binFile[0].toLowerCase();
        final jsonPath = '$jsonBaseDir/$firstChar/$binFile';
        final jsonFile = File(jsonPath);

        if (!await jsonFile.exists()) {
          debugPrint('[HRV] JSON not found: $jsonPath');
          continue;
        }

        try {
          final content = await jsonFile.readAsString();
          final List<dynamic> readings = json.decode(content) as List<dynamic>;
          if (readings.isEmpty) continue;

          final sleepStartMs = sleepStart.millisecondsSinceEpoch;
          final sleepEndMs = sleepEnd.millisecondsSinceEpoch;

          for (final reading in readings) {
            final rMs = reading['start_time'] as int?;
            final rmssd = (reading['rmssd'] as num?)?.toDouble();
            if (rMs == null || rmssd == null || rmssd <= 0) continue;
            if (rMs >= sleepStartMs && rMs <= sleepEndMs) {
              allRmssdValues.add(rmssd);
            }
          }
        } catch (e) {
          debugPrint('[HRV] Error parsing $jsonPath: $e');
        }
      }

      if (allRmssdValues.isEmpty) {
        debugPrint(
          '[HRV] No valid RMSSD data within sleep window for $dateKey.',
        );
        continue;
      }

      // 7. Outlier filter: remove values > 2 standard deviations from the median
      final sorted = List<double>.from(allRmssdValues)..sort();
      final n = sorted.length;
      final median = n.isOdd
          ? sorted[n ~/ 2]
          : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2.0;
      final mean0 = allRmssdValues.reduce((a, b) => a + b) / n;
      final variance =
          allRmssdValues
              .map((v) => (v - mean0) * (v - mean0))
              .reduce((a, b) => a + b) /
          n;
      final stdDev = math.sqrt(variance);
      final filteredValues = allRmssdValues
          .where((v) => v >= median - 2 * stdDev && v <= median + 2 * stdDev)
          .toList();

      debugPrint(
        '[HRV] $dateKey: $n raw readings → ${filteredValues.length} after outlier filter '
        '(median=${median.toStringAsFixed(1)}, σ=${stdDev.toStringAsFixed(1)})',
      );

      if (filteredValues.isEmpty) {
        debugPrint('[HRV] All values were outliers for $dateKey – skipping.');
        continue;
      }

      // 8. RMSSD_night = sqrt( mean( RMSSD_i² ) )  — quadratic mean
      final sumOfSquares = filteredValues
          .map((v) => v * v)
          .reduce((a, b) => a + b);
      final sleepHrv = math.sqrt(sumOfSquares / filteredValues.length);
      debugPrint(
        '[HRV] Sleep $dateKey: RMS-RMSSD = ${sleepHrv.toStringAsFixed(1)} ms '
        '(n=${filteredValues.length})',
      );

      // 8. Write to Health Connect
      try {
        _logOffset("WRITE (HRV)", sleepEnd);
        final success = await _writeWithRetry(
          () => _health.writeHealthData(
            value: sleepHrv,
            type: HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
            startTime: sleepEnd,
            endTime: sleepEnd,
            recordingMethod: RecordingMethod.manual,
          ),
          label: 'HRV $dateKey',
        );

        if (success) {
          debugPrint('[HRV] ✅ Written HRV $sleepHrv ms for $dateKey');
          importedSet.add(dateKey);
          importedCount++;
        } else {
          debugPrint('[HRV] ❌ Failed to write HRV for $dateKey');
        }
      } catch (e) {
        debugPrint('[HRV] Error writing to Health Connect for $dateKey: $e');
      }
      await Future.delayed(_writeDelay);
    }

    // 9. Persist imported dates
    await prefs.setStringList(_importedHrvDatesKey, importedSet.toList());
    debugPrint(
      '[HRV] Import complete. $importedCount new HRV records written.',
    );
    return SamsungImportResult(imported: importedCount);
  }
}
