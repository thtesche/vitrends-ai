import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSettings {
  final double heartRateTarget;
  final double activityTarget;
  final double sleepTarget;
  final double nutritionTarget;

  UserSettings({
    this.heartRateTarget = 60.0,
    this.activityTarget = 10000.0,
    this.sleepTarget = 8.0,
    this.nutritionTarget = 2000.0,
  });

  UserSettings copyWith({
    double? heartRateTarget,
    double? activityTarget,
    double? sleepTarget,
    double? nutritionTarget,
  }) {
    return UserSettings(
      heartRateTarget: heartRateTarget ?? this.heartRateTarget,
      activityTarget: activityTarget ?? this.activityTarget,
      sleepTarget: sleepTarget ?? this.sleepTarget,
      nutritionTarget: nutritionTarget ?? this.nutritionTarget,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<UserSettings> {
  static const _keyHeart = 'target_heart';
  static const _keyActivity = 'target_activity';
  static const _keySleep = 'target_sleep';
  static const _keyNutrition = 'target_nutrition';

  @override
  Future<UserSettings> build() async {
    final prefs = await SharedPreferences.getInstance();

    return UserSettings(
      heartRateTarget: prefs.getDouble(_keyHeart) ?? 60.0,
      activityTarget: prefs.getDouble(_keyActivity) ?? 10000.0,
      sleepTarget: prefs.getDouble(_keySleep) ?? 8.0,
      nutritionTarget: prefs.getDouble(_keyNutrition) ?? 2000.0,
    );
  }

  Future<void> updateSettings({
    double? heartRate,
    double? activity,
    double? sleep,
    double? nutrition,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (heartRate != null) await prefs.setDouble(_keyHeart, heartRate);
    if (activity != null) await prefs.setDouble(_keyActivity, activity);
    if (sleep != null) await prefs.setDouble(_keySleep, sleep);
    if (nutrition != null) await prefs.setDouble(_keyNutrition, nutrition);

    // Update state
    if (state.value != null) {
      state = AsyncData(
        state.value!.copyWith(
          heartRateTarget: heartRate,
          activityTarget: activity,
          sleepTarget: sleep,
          nutritionTarget: nutrition,
        ),
      );
    }
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, UserSettings>(
  () => SettingsNotifier(),
);
