import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DietaryPreference {
  vegan('Vegan'),
  vegetarian('Vegetarisch'),
  flexitarian('Flexitarisch'),
  omnivore('Omnivor (Allesesser)');

  final String label;
  const DietaryPreference(this.label);
}

class UserSettings {
  final double heartRateTarget;
  final double activityTarget;
  final double sleepTarget;
  final double nutritionTarget;
  final int birthYear;
  final double height;
  final double weight;
  final DietaryPreference dietaryPreference;

  UserSettings({
    this.heartRateTarget = 60.0,
    this.activityTarget = 10000.0,
    this.sleepTarget = 8.0,
    this.nutritionTarget = 2000.0,
    this.birthYear = 1990,
    this.height = 1.75,
    this.weight = 75.0,
    this.dietaryPreference = DietaryPreference.omnivore,
  });

  UserSettings copyWith({
    double? heartRateTarget,
    double? activityTarget,
    double? sleepTarget,
    double? nutritionTarget,
    int? birthYear,
    double? height,
    double? weight,
    DietaryPreference? dietaryPreference,
  }) {
    return UserSettings(
      heartRateTarget: heartRateTarget ?? this.heartRateTarget,
      activityTarget: activityTarget ?? this.activityTarget,
      sleepTarget: sleepTarget ?? this.sleepTarget,
      nutritionTarget: nutritionTarget ?? this.nutritionTarget,
      birthYear: birthYear ?? this.birthYear,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      dietaryPreference: dietaryPreference ?? this.dietaryPreference,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<UserSettings> {
  static const _keyHeart = 'target_heart';
  static const _keyActivity = 'target_activity';
  static const _keySleep = 'target_sleep';
  static const _keyNutrition = 'target_nutrition';
  static const _keyBirthYear = 'user_birth_year';
  static const _keyHeight = 'user_height';
  static const _keyWeight = 'user_weight';
  static const _keyDiet = 'user_diet';

  @override
  Future<UserSettings> build() async {
    final prefs = await SharedPreferences.getInstance();

    final dietString = prefs.getString(_keyDiet);
    final dietPref = DietaryPreference.values.firstWhere(
      (e) => e.name == dietString,
      orElse: () => DietaryPreference.omnivore,
    );

    return UserSettings(
      heartRateTarget: prefs.getDouble(_keyHeart) ?? 60.0,
      activityTarget: prefs.getDouble(_keyActivity) ?? 10000.0,
      sleepTarget: prefs.getDouble(_keySleep) ?? 8.0,
      nutritionTarget: prefs.getDouble(_keyNutrition) ?? 2000.0,
      birthYear: prefs.getInt(_keyBirthYear) ?? 1990,
      height: prefs.getDouble(_keyHeight) ?? 1.75,
      weight: prefs.getDouble(_keyWeight) ?? 75.0,
      dietaryPreference: dietPref,
    );
  }

  Future<void> updateSettings({
    double? heartRate,
    double? activity,
    double? sleep,
    double? nutrition,
    int? birthYear,
    double? height,
    double? weight,
    DietaryPreference? dietaryPreference,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (heartRate != null) await prefs.setDouble(_keyHeart, heartRate);
    if (activity != null) await prefs.setDouble(_keyActivity, activity);
    if (sleep != null) await prefs.setDouble(_keySleep, sleep);
    if (nutrition != null) await prefs.setDouble(_keyNutrition, nutrition);
    if (birthYear != null) await prefs.setInt(_keyBirthYear, birthYear);
    if (height != null) await prefs.setDouble(_keyHeight, height);
    if (weight != null) await prefs.setDouble(_keyWeight, weight);
    if (dietaryPreference != null) {
      await prefs.setString(_keyDiet, dietaryPreference.name);
    }

    // Update state
    if (state.value != null) {
      state = AsyncData(
        state.value!.copyWith(
          heartRateTarget: heartRate,
          activityTarget: activity,
          sleepTarget: sleep,
          nutritionTarget: nutrition,
          birthYear: birthYear,
          height: height,
          weight: weight,
          dietaryPreference: dietaryPreference,
        ),
      );
    }
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, UserSettings>(
  () => SettingsNotifier(),
);
