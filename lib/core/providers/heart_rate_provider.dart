import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/health_repository.dart';
import '../../data/datasources/local_health_datasource.dart';
import '../../domain/entities/vital_data.dart';

import 'package:flutter/foundation.dart';

import 'package:health/health.dart';

import 'ai_provider.dart';
import 'settings_provider.dart';
import 'health_permission_provider.dart';
import 'data_provenance.dart';
import '../services/cancel_token.dart';

/// Language the AI should reply in, following the active app locale.
String _aiLanguage() {
  final locales = PlatformDispatcher.instance.locales;
  final code = locales.isNotEmpty ? locales.first.languageCode : 'de';
  return code == 'de' ? 'Deutsch' : 'English';
}

final healthDataSourceProvider = Provider<HealthRepository>((ref) {
  return LocalHealthDataSource();
});

class HeartRateData {
  final double value;
  final DateTime timestamp;

  HeartRateData(this.value, this.timestamp);
}

Future<VitalDataResult<List<HeartRateData>>> _fetchHeartRateData(
  Ref ref,
  int days,
) async {
  final permissionState = ref.watch(healthPermissionProvider);
  if (permissionState.status == HealthPermissionStatus.denied) {
    return VitalDataResult.generated(_mockHeartRateData(days));
  }

  final dataSource = ref.watch(healthDataSourceProvider);
  final now = DateTime.now();
  final startDate = now.subtract(Duration(days: days));

  try {
    // Fetch RESTING_HEART_RATE, HEART_RATE and SLEEP_SESSION
    final Object allDataObj = await dataSource.getVitalData(
      startDate,
      now,
      '',
      types: [
        HealthDataType.RESTING_HEART_RATE,
        HealthDataType.HEART_RATE,
        HealthDataType.SLEEP_SESSION,
      ],
    );
    final allData = allDataObj as List<VitalData>;

    // Filter out resting heart rates
    final restingHeartRates = allData
        .where((d) => d.type == HealthDataType.RESTING_HEART_RATE.name)
        .toList();

    // Get the resting heart rate per day
    Map<String, HeartRateData> dailyRestingHRs = {};

    // 1. First Tier: Pure RESTING_HEART_RATE
    if (restingHeartRates.isNotEmpty) {
      debugPrint(
        "DEBUG CHART DATA: Using pure RESTING_HEART_RATE data for $days days.",
      );
      for (var hr in restingHeartRates) {
        final dateKey =
            '${hr.timestamp.year}-${hr.timestamp.month.toString().padLeft(2, '0')}-${hr.timestamp.day.toString().padLeft(2, '0')}';

        if (!dailyRestingHRs.containsKey(dateKey) ||
            hr.timestamp.isAfter(dailyRestingHRs[dateKey]!.timestamp)) {
          dailyRestingHRs[dateKey] = HeartRateData(hr.value, hr.timestamp);
        }
      }
    }

    // 2. Second Tier: Calculate from Sleep Sessions & General Heart Rate
    if (dailyRestingHRs.isEmpty) {
      final sleepSessions = allData
          .where((d) => d.type == HealthDataType.SLEEP_SESSION.name)
          .toList();
      final generalHeartRates = allData
          .where((d) => d.type == HealthDataType.HEART_RATE.name)
          .toList();

      if (sleepSessions.isNotEmpty && generalHeartRates.isNotEmpty) {
        debugPrint(
          "DEBUG CHART DATA: Fallback to Sleep Session (last 10m sleep + first 10m awake) for $days days.",
        );

        for (var sleep in sleepSessions) {
          final endTime = sleep.endDate;
          final awakeTime = endTime ?? sleep.timestamp;

          final dateKey =
              '${awakeTime.year}-${awakeTime.month.toString().padLeft(2, '0')}-${awakeTime.day.toString().padLeft(2, '0')}';

          if (dailyRestingHRs.containsKey(dateKey)) continue;

          final tenMinsBeforeWake = awakeTime.subtract(
            const Duration(minutes: 10),
          );
          final tenMinsAfterWake = awakeTime.add(const Duration(minutes: 10));

          final hrInWindow = generalHeartRates.where((hr) {
            return hr.timestamp.isAfter(tenMinsBeforeWake) &&
                hr.timestamp.isBefore(tenMinsAfterWake);
          }).toList();

          if (hrInWindow.isNotEmpty) {
            final sum = hrInWindow.fold(
              0.0,
              (prev, element) => prev + element.value,
            );
            final avg = sum / hrInWindow.length;
            dailyRestingHRs[dateKey] = HeartRateData(avg, awakeTime);
          }
        }
      }

      // 3. Third Tier: Fallback to Daily Minimum of general HEART_RATE
      if (dailyRestingHRs.isEmpty && generalHeartRates.isNotEmpty) {
        debugPrint(
          "DEBUG CHART DATA: Fallback to general HEART_RATE minimum for $days days.",
        );

        for (var hr in generalHeartRates) {
          final dateKey =
              '${hr.timestamp.year}-${hr.timestamp.month.toString().padLeft(2, '0')}-${hr.timestamp.day.toString().padLeft(2, '0')}';

          if (!dailyRestingHRs.containsKey(dateKey) ||
              hr.value < dailyRestingHRs[dateKey]!.value) {
            dailyRestingHRs[dateKey] = HeartRateData(hr.value, hr.timestamp);
          }
        }
      }
    }

    // 4. Ultimate Fallback: Proxy data
    if (dailyRestingHRs.isEmpty) {
      debugPrint(
        "DEBUG CHART DATA: No heart rate data at all. Using proxy/mock data.",
      );
      return VitalDataResult.generated(
        List.generate(days, (i) {
          final date = now.subtract(Duration(days: days - 1 - i));
          return HeartRateData(60.0 + math.Random().nextInt(10), date);
        }),
      );
    }

    final sortedDays = dailyRestingHRs.keys.toList()..sort();
    return VitalDataResult.real(
      sortedDays.map((day) => dailyRestingHRs[day]!).toList(),
    );
  } catch (e) {
    debugPrint("Error fetching heart rate: $e");
    if (e.toString().contains('SecurityException')) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    return VitalDataResult.generated(_mockHeartRateData(days));
  }
}

List<HeartRateData> _mockHeartRateData(int days) {
  final now = DateTime.now();
  return List.generate(days, (i) {
    final date = now.subtract(Duration(days: days - 1 - i));
    return HeartRateData(60.0 + math.Random().nextInt(10), date);
  });
}

final heartRateProvider = FutureProvider<VitalDataResult<List<HeartRateData>>>((
  ref,
) async {
  return _fetchHeartRateData(ref, 7);
});

final heartRateDetailProvider =
    FutureProvider<VitalDataResult<List<HeartRateData>>>((ref) async {
      return _fetchHeartRateData(ref, 30);
    });

final heartRateInsightProvider = FutureProvider.autoDispose<String>((
  ref,
) async {
  final token = CancelToken();
  ref.onDispose(() => token.cancel());

  final heartRateAsync = ref.watch(heartRateProvider);
  final settingsAsync = ref.watch(settingsProvider);

  if (heartRateAsync.isLoading || settingsAsync.isLoading) {
    return 'Analysiere Daten...';
  }

  final heartRateResult = heartRateAsync.value;
  final settings = settingsAsync.value ?? UserSettings();

  // Never let the AI comment on generated sample data as if it were real.
  if (heartRateResult != null && heartRateResult.isGenerated) {
    return 'Beispielwerte – keine echten Daten.';
  }

  final heartRates = heartRateResult?.data ?? [];
  if (heartRates.isEmpty) {
    return 'Keine Herzfrequenzdaten verfügbar zur Analyse.';
  }

  final latest = heartRates.last.value.toInt();
  final avg =
      (heartRates.map((e) => e.value).reduce((a, b) => a + b) /
              heartRates.length)
          .toInt();

  final age = DateTime.now().year - settings.birthYear;

  final prompt = _aiLanguage() == 'English'
      ? '''
You are a personal AI fitness coach.
The user is $age years old.
The user's average daily resting heart rate over the last days was: ${heartRates.map((e) => e.value.toInt()).join(', ')} bpm.
Today the value is $latest bpm. The weekly average is $avg bpm.

The personal resting heart rate goal is ${settings.heartRateTarget} bpm.

Give ONE single, short, motivating or informative sentence (max 15 words) analysing or commenting on these values.
Consider the user's age for a medically plausible interpretation.
No greeting. No Markdown. Only the sentence.
'''
      : '''
Du bist ein persönlicher KI-Fitness-Coach.
Der Nutzer ist $age Jahre alt.
Die durchschnittliche tägliche Herzfrequenz (Ruhepuls) des Nutzers der letzten Tage war: ${heartRates.map((e) => e.value.toInt()).join(', ')} bpm.
Heute liegt der Wert bei $latest bpm. Der Durchschnitt der Woche ist $avg bpm.

Das persönliche Ruhepuls-Ziel des Nutzers liegt bei ${settings.heartRateTarget} bpm.

Bitte gib mir EINEN EINZIGEN, kurzen, motivierenden oder informativen Satz (max. 15 Wörter), der diese Werte analysiert oder kommentiert.
Berücksichtige dabei das Alter des Nutzers für eine medizinisch plausiblere Einordnung.
Keine Begrüßung. Kein Markdown. Nur der Satz.
''';

  final aiService = ref.read(aiServiceProvider);
  try {
    final response = await aiService.generateText(prompt, cancelToken: token);
    if (response != null && response.trim().isNotEmpty) {
      return response.trim();
    }
  } catch (e) {
    debugPrint("Error fetching heart rate insight: $e");
  }

  // Fallback
  return latest < 60
      ? 'Dein Ruhepuls ist im optimalen Bereich.'
      : 'Achte auf ausreichend Erholung.';
});
