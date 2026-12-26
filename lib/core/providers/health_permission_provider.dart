import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';

import 'heart_rate_provider.dart';
import '../services/app_log_service.dart';

enum HealthPermissionStatus {
  undetermined,
  granted,
  denied,
  restricted, // System restricted (e.g. no Health Connect)
}

class HealthPermissionState {
  final HealthPermissionStatus status;
  final bool canReadOtherApps;

  HealthPermissionState({required this.status, required this.canReadOtherApps});

  HealthPermissionState copyWith({
    HealthPermissionStatus? status,
    bool? canReadOtherApps,
  }) {
    return HealthPermissionState(
      status: status ?? this.status,
      canReadOtherApps: canReadOtherApps ?? this.canReadOtherApps,
    );
  }
}

class HealthPermissionNotifier extends Notifier<HealthPermissionState> {
  @override
  HealthPermissionState build() {
    // We can't call async checkPermissions here directly in build for sync state,
    // but we can trigger it.
    Future.microtask(() => checkPermissions());

    return HealthPermissionState(
      status: HealthPermissionStatus.undetermined,
      canReadOtherApps: true, // Optimistic default
    );
  }

  /// Kern-Typen, deren Gewährung über "App funktioniert" entscheidet.
  /// optionale Typen (Blutdruck, Wasser, Kalorien ...) blockieren nicht.
  static const _coreTypes = [
    HealthDataType.STEPS,
    HealthDataType.HEART_RATE,
    HealthDataType.SLEEP_SESSION,
    HealthDataType.NUTRITION,
    HealthDataType.WEIGHT,
  ];

  Future<void> checkPermissions() async {
    final health = Health();

    try {
      final hasPermissions = await health.hasPermissions(_coreTypes);
      if (hasPermissions == true) {
        // Erfolg heißt: Lesen ist freigegeben. Ein früher per
        // SecurityException gesetztes "Andere Apps"-Flag ist damit hinfällig
        // (Self-Healing nach granting in den Einstellungen).
        state = state.copyWith(
          status: HealthPermissionStatus.granted,
          canReadOtherApps: true,
        );
        // Ask for history access once (no-op if already authorized).
        await _requestHistoryAccess();
      } else if (state.status == HealthPermissionStatus.undetermined) {
        // Fresh install: user has never been asked yet. Trigger the single
        // consolidated consent flow instead of silently marking as denied.
        await requestPermissions();
      } else {
        state = state.copyWith(status: HealthPermissionStatus.denied);
      }
    } catch (e) {
      state = state.copyWith(status: HealthPermissionStatus.restricted);
    }
  }

  Future<void> requestPermissions() async {
    final types = [
      HealthDataType.STEPS,
      HealthDataType.HEART_RATE,
      HealthDataType.RESTING_HEART_RATE,
      HealthDataType.SLEEP_SESSION,
      HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
      HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
      HealthDataType.HEIGHT,
      HealthDataType.WEIGHT,
      HealthDataType.NUTRITION,
      HealthDataType.WATER,
      HealthDataType.ACTIVE_ENERGY_BURNED,
      // TOTAL_CALORIES_BURNED existiert nur auf Android (Health 14 Regression);
      // iOS bekommt stattdessen BASAL_ENERGY_BURNED. Auf Android zusätzlich
      // BASAL_ENERGY_BURNED für den BMR-Lesezugriff (optional, kein Blocker).
      if (Platform.isAndroid) ...[
        HealthDataType.TOTAL_CALORIES_BURNED,
        HealthDataType.BASAL_ENERGY_BURNED,
      ],
      if (!Platform.isAndroid) HealthDataType.BASAL_ENERGY_BURNED,
    ];

    final permissions = List.filled(types.length, HealthDataAccess.READ_WRITE);

    try {
      // Already-granted types must not re-trigger the consent flow
      // (e.g. after reinstall, where Health Connect keeps permissions).
      final alreadyGranted = await Health().hasPermissions(types);
      if (alreadyGranted == true) {
        state = state.copyWith(
          status: HealthPermissionStatus.granted,
          canReadOtherApps: true,
        );
        ref.invalidate(healthDataSourceProvider);
        await _requestHistoryAccess();
        return;
      }

      await Health().requestAuthorization(types, permissions: permissions);
      // Status hängt an den Kern-Typen, nicht am Alles-oder-nichts-Ergebnis:
      // optionale Typen dürfen den Rest nicht blockieren.
      final coreGranted = await Health().hasPermissions(_coreTypes);
      state = state.copyWith(
        status: coreGranted == true
            ? HealthPermissionStatus.granted
            : HealthPermissionStatus.denied,
        canReadOtherApps: true,
      );
      ref.invalidate(healthDataSourceProvider);
      await _requestHistoryAccess();
    } catch (e) {
      if (e.toString().contains('SecurityException')) {
        state = state.copyWith(
          status: HealthPermissionStatus
              .granted, // Permissions might be granted but "Other apps" blocked
          canReadOtherApps: false,
        );
      } else {
        state = state.copyWith(status: HealthPermissionStatus.denied);
      }
    }
  }

  /// Requests Health Connect history access so data older than 30 days can be
  /// read (e.g. the 12-month weight chart). Android-only; silently skipped if
  /// the feature is unavailable or already authorized.
  Future<void> _requestHistoryAccess() async {
    if (!Platform.isAndroid) return;

    final health = Health();
    try {
      if (!await health.isHealthDataHistoryAvailable()) return;
      if (await health.isHealthDataHistoryAuthorized()) return;
      await health.requestHealthDataHistoryAuthorization();
    } catch (e) {
      debugPrint('Error requesting health data history access: $e');
    }
  }

  void setOtherAppsAccess(bool granted) {
    if (state.canReadOtherApps != granted) {
      if (!granted) {
        AppLogService.instance.warning(
          'HealthPermission',
          'Lesezugriff verweigert (SecurityException) – '
              '"Berechtigung fehlt (Andere Apps)" wird angezeigt. '
              'Status: ${state.status}',
        );
      }
      state = state.copyWith(canReadOtherApps: granted);
    }
  }
}

final healthPermissionProvider =
    NotifierProvider<HealthPermissionNotifier, HealthPermissionState>(() {
      return HealthPermissionNotifier();
    });
