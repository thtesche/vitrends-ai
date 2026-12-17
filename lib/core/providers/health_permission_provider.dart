import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';

import 'heart_rate_provider.dart';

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

  Future<void> checkPermissions() async {
    final health = Health();

    final types = [
      HealthDataType.STEPS,
      HealthDataType.HEART_RATE,
      HealthDataType.NUTRITION,
      HealthDataType.WEIGHT,
    ];

    try {
      final hasPermissions = await health.hasPermissions(types);
      if (hasPermissions == true) {
        state = state.copyWith(status: HealthPermissionStatus.granted);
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
      // iOS bekommt stattdessen BASAL_ENERGY_BURNED.
      if (Platform.isAndroid) HealthDataType.TOTAL_CALORIES_BURNED,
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
        return;
      }

      final authorized = await Health().requestAuthorization(
        types,
        permissions: permissions,
      );
      if (authorized) {
        state = state.copyWith(
          status: HealthPermissionStatus.granted,
          canReadOtherApps: true, // Reset on new authorization
        );
        ref.invalidate(healthDataSourceProvider);
      } else {
        state = state.copyWith(status: HealthPermissionStatus.denied);
      }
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

  void setOtherAppsAccess(bool granted) {
    if (state.canReadOtherApps != granted) {
      state = state.copyWith(canReadOtherApps: granted);
    }
  }
}

final healthPermissionProvider =
    NotifierProvider<HealthPermissionNotifier, HealthPermissionState>(() {
      return HealthPermissionNotifier();
    });
