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

enum ActivityLevel {
  sedentary('Wenig bis gar keine Bewegung', 1.2),
  lightlyActive('Leichte Bewegung', 1.375),
  moderatelyActive('Mittlere Bewegung', 1.55),
  veryActive('Hohe Bewegung', 1.725),
  extraActive('Extreme Bewegung', 1.9);

  final String label;
  final double multiplier;
  const ActivityLevel(this.label, this.multiplier);
}

class UserSettings {
  final double heartRateTarget;
  final double activityTarget;
  final double sleepTarget;
  final int birthYear;
  final double height;
  final double weight;
  final DietaryPreference dietaryPreference;
  final ActivityLevel activityLevel;

  final String? ollamaBaseUrl;

  UserSettings({
    this.heartRateTarget = 60.0,
    this.activityTarget = 10000.0,
    this.sleepTarget = 8.0,
    this.birthYear = 1990,
    this.height = 1.75,
    this.weight = 75.0,
    this.dietaryPreference = DietaryPreference.omnivore,
    this.activityLevel = ActivityLevel.moderatelyActive,
    this.ollamaBaseUrl,
  });

  UserSettings copyWith({
    double? heartRateTarget,
    double? activityTarget,
    double? sleepTarget,
    int? birthYear,
    double? height,
    double? weight,
    DietaryPreference? dietaryPreference,
    ActivityLevel? activityLevel,
    String? ollamaBaseUrl,
  }) {
    return UserSettings(
      heartRateTarget: heartRateTarget ?? this.heartRateTarget,
      activityTarget: activityTarget ?? this.activityTarget,
      sleepTarget: sleepTarget ?? this.sleepTarget,
      birthYear: birthYear ?? this.birthYear,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      dietaryPreference: dietaryPreference ?? this.dietaryPreference,
      activityLevel: activityLevel ?? this.activityLevel,
      ollamaBaseUrl: ollamaBaseUrl ?? this.ollamaBaseUrl,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<UserSettings> {
  static const _keyHeart = 'target_heart';
  static const _keyActivity = 'target_activity';
  static const _keySleep = 'target_sleep';
  static const _keyBirthYear = 'user_birth_year';
  static const _keyHeight = 'user_height';
  static const _keyWeight = 'user_weight';
  static const _keyDiet = 'user_diet';
  static const _keyActivityLevel = 'user_activity_level';
  static const _keyOllamaUrl = 'ollama_base_url';

  @override
  Future<UserSettings> build() async {
    final prefs = await SharedPreferences.getInstance();

    final dietString = prefs.getString(_keyDiet);
    final dietPref = DietaryPreference.values.firstWhere(
      (e) => e.name == dietString,
      orElse: () => DietaryPreference.omnivore,
    );

    final activityLvlString = prefs.getString(_keyActivityLevel);
    final actLevel = ActivityLevel.values.firstWhere(
      (e) => e.name == activityLvlString,
      orElse: () => ActivityLevel.moderatelyActive,
    );

    return UserSettings(
      heartRateTarget: prefs.getDouble(_keyHeart) ?? 60.0,
      activityTarget: prefs.getDouble(_keyActivity) ?? 10000.0,
      sleepTarget: prefs.getDouble(_keySleep) ?? 8.0,
      birthYear: prefs.getInt(_keyBirthYear) ?? 1990,
      height: prefs.getDouble(_keyHeight) ?? 1.75,
      weight: prefs.getDouble(_keyWeight) ?? 75.0,
      dietaryPreference: dietPref,
      activityLevel: actLevel,
      ollamaBaseUrl: prefs.getString(_keyOllamaUrl),
    );
  }

  Future<void> updateSettings({
    double? heartRate,
    double? activity,
    double? sleep,
    int? birthYear,
    double? height,
    double? weight,
    DietaryPreference? dietaryPreference,
    ActivityLevel? activityLevel,
    String? ollamaBaseUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (heartRate != null) await prefs.setDouble(_keyHeart, heartRate);
    if (activity != null) await prefs.setDouble(_keyActivity, activity);
    if (sleep != null) await prefs.setDouble(_keySleep, sleep);
    if (birthYear != null) await prefs.setInt(_keyBirthYear, birthYear);
    if (height != null) await prefs.setDouble(_keyHeight, height);
    if (weight != null) await prefs.setDouble(_keyWeight, weight);
    if (dietaryPreference != null) {
      await prefs.setString(_keyDiet, dietaryPreference.name);
    }
    if (activityLevel != null) {
      await prefs.setString(_keyActivityLevel, activityLevel.name);
    }
    if (ollamaBaseUrl != null) {
      await prefs.setString(_keyOllamaUrl, ollamaBaseUrl);
    }

    // Update state
    if (state.value != null) {
      state = AsyncData(
        state.value!.copyWith(
          heartRateTarget: heartRate,
          activityTarget: activity,
          sleepTarget: sleep,
          birthYear: birthYear,
          height: height,
          weight: weight,
          dietaryPreference: dietaryPreference,
          activityLevel: activityLevel,
          ollamaBaseUrl: ollamaBaseUrl,
        ),
      );
    }
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, UserSettings>(
  () => SettingsNotifier(),
);
