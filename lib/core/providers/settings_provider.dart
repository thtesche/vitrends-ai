import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/secure_key_store.dart';

enum DietaryPreference {
  vegan('Vegan'),
  vegetarian('Vegetarisch'),
  flexitarian('Flexitarisch'),
  omnivore('Omnivor (Allesesser)');

  final String label;
  const DietaryPreference(this.label);
}

enum Gender { male, female }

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

  /// Geschlecht fuer die Grundumsatz-Formel (Mifflin-St Jeor);
  /// null solange der Nutzer nichts angegeben hat.
  final Gender? gender;

  final String? openaiBaseUrl;
  final String? openaiFallbackBaseUrl;
  final String? openaiModel;

  /// Never persisted in shared_preferences; loaded from secure storage.
  final String? openaiApiKey;

  UserSettings({
    this.heartRateTarget = 60.0,
    this.activityTarget = 10000.0,
    this.sleepTarget = 8.0,
    this.birthYear = 1990,
    this.height = 1.75,
    this.weight = 75.0,
    this.dietaryPreference = DietaryPreference.omnivore,
    this.activityLevel = ActivityLevel.moderatelyActive,
    this.gender,
    this.openaiBaseUrl,
    this.openaiFallbackBaseUrl,
    this.openaiModel,
    this.openaiApiKey,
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
    Gender? gender,
    String? openaiBaseUrl,
    String? openaiFallbackBaseUrl,
    String? openaiModel,
    String? openaiApiKey,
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
      gender: gender ?? this.gender,
      openaiBaseUrl: openaiBaseUrl ?? this.openaiBaseUrl,
      openaiFallbackBaseUrl:
          openaiFallbackBaseUrl ?? this.openaiFallbackBaseUrl,
      openaiModel: openaiModel ?? this.openaiModel,
      openaiApiKey: openaiApiKey ?? this.openaiApiKey,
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
  static const _keyGender = 'user_gender';
  static const _keyOpenAiBaseUrl = 'openai_base_url';
  static const _keyOpenAiFallbackBaseUrl = 'openai_fallback_base_url';
  static const _keyOpenAiModel = 'openai_model';
  static const _secureApiKey = 'openai_api_key';

  final SecureKeyValueStore _secureStore;

  SettingsNotifier({SecureKeyValueStore? secureStore})
    : _secureStore = secureStore ?? FlutterSecureKeyValueStore();

  @override
  Future<UserSettings> build() async {
    final prefs = await SharedPreferences.getInstance();

    final dietString = prefs.getString(_keyDiet);
    final dietPref = DietaryPreference.values.firstWhere(
      (e) => e.name == dietString,
      orElse: () => DietaryPreference.omnivore,
    );

    final genderString = prefs.getString(_keyGender);
    Gender? gender;
    if (genderString == Gender.male.name) {
      gender = Gender.male;
    } else if (genderString == Gender.female.name) {
      gender = Gender.female;
    }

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
      gender: gender,
      openaiBaseUrl: prefs.getString(_keyOpenAiBaseUrl),
      openaiFallbackBaseUrl: prefs.getString(_keyOpenAiFallbackBaseUrl),
      openaiModel: prefs.getString(_keyOpenAiModel),
      openaiApiKey: await readSecretOrNull(_secureStore, _secureApiKey),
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
    Gender? gender,
    String? openaiBaseUrl,
    String? openaiFallbackBaseUrl,
    String? openaiModel,
    String? openaiApiKey,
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
    if (gender != null) {
      await prefs.setString(_keyGender, gender.name);
    }
    if (openaiBaseUrl != null) {
      await prefs.setString(_keyOpenAiBaseUrl, openaiBaseUrl);
    }
    if (openaiFallbackBaseUrl != null) {
      await prefs.setString(_keyOpenAiFallbackBaseUrl, openaiFallbackBaseUrl);
    }
    if (openaiModel != null) {
      await prefs.setString(_keyOpenAiModel, openaiModel);
    }
    if (openaiApiKey != null) {
      if (openaiApiKey.isEmpty) {
        await _secureStore.delete(_secureApiKey);
      } else {
        await _secureStore.write(_secureApiKey, openaiApiKey);
      }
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
          openaiBaseUrl: openaiBaseUrl,
          openaiFallbackBaseUrl: openaiFallbackBaseUrl,
          openaiModel: openaiModel,
          openaiApiKey: openaiApiKey,
        ),
      );
    }
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, UserSettings>(
  () => SettingsNotifier(),
);
