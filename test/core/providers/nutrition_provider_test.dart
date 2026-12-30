import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/core/providers/nutrition_provider.dart';
import 'package:vitrends_ai/core/providers/heart_rate_provider.dart';
import 'package:vitrends_ai/core/providers/settings_provider.dart';
import 'package:vitrends_ai/domain/repositories/health_repository.dart';
import 'package:vitrends_ai/domain/entities/vital_data.dart';
import 'package:vitrends_ai/domain/entities/daily_nutrition.dart';
import 'package:vitrends_ai/domain/entities/eaten_meal.dart';
import 'package:health/health.dart';
import 'package:vitrends_ai/domain/models/nutrition_result.dart';
import 'package:vitrends_ai/core/providers/health_permission_provider.dart';
import 'package:vitrends_ai/core/providers/body_provider.dart';
import 'package:vitrends_ai/core/providers/data_provenance.dart';

class MockHealthDataSource implements HealthRepository {
  double mockBmr = 1500.0;
  double mockActiveEnergy = 500.0;

  @override
  Future<double> getLatestBMR() async => mockBmr;

  @override
  Future<double> getActiveEnergyBurnedToday() async => mockActiveEnergy;

  @override
  Future<Map<DateTime, double>> getHistoricalActiveEnergyBurned(
    DateTime start,
    DateTime end,
  ) async => {};

  @override
  Future<List<VitalData>> getVitalData(
    DateTime start,
    DateTime end,
    String type, {
    List<HealthDataType>? types,
  }) async => [];

  @override
  Future<List<DailyNutrition>> getDailyNutrition(
    DateTime start,
    DateTime end,
  ) async => [];

  @override
  Future<void> recordWaterIntake(double liters, {DateTime? date}) async {}

  @override
  Future<void> saveNutritionData(
    NutritionResult result, {
    DateTime? date,
  }) async {}

  @override
  Future<List<EatenMeal>> getEatenMeals(DateTime start, DateTime end) async {
    return [];
  }

  @override
  Future<bool> deleteHealthRecord(EatenMeal meal) async => true;

  @override
  Future<bool> hasHighIntensityWorkoutToday() async => false;
}

class MockSettingsNotifier extends SettingsNotifier {
  final UserSettings settings;
  MockSettingsNotifier(this.settings);

  @override
  Future<UserSettings> build() async => settings;
}

class MockHealthPermissionNotifier extends HealthPermissionNotifier {
  @override
  HealthPermissionState build() {
    return HealthPermissionState(
      status: HealthPermissionStatus.granted,
      canReadOtherApps: true,
    );
  }

  @override
  Future<void> checkPermissions() async {}
}

void main() {
  group('dailyEnergyTargetProvider Tests', () {
    late MockHealthDataSource mockDataSource;

    setUp(() {
      mockDataSource = MockHealthDataSource();
    });

    test('calculates correct target with high active energy', () async {
      mockDataSource.mockBmr = 1500.0;
      mockDataSource.mockActiveEnergy = 800.0;

      final container = ProviderContainer(
        overrides: [
          healthPermissionProvider.overrideWith(
            () => MockHealthPermissionNotifier(),
          ),
          healthDataSourceProvider.overrideWithValue(mockDataSource),
          bodyWeightProvider.overrideWith(
            (ref) => Future.value(VitalDataResult.real([])),
          ),
          settingsProvider.overrideWith(
            () => MockSettingsNotifier(
              UserSettings(
                birthYear: 1990,
                height: 1.75,
                weight: 75.0,
                activityLevel: ActivityLevel.moderatelyActive,
              ),
            ),
          ),
        ],
      );

      final target = await container.read(dailyEnergyTargetProvider.future);
      // BMR = 1500
      // activityLevel = moderatelyActive (1.55)
      // baseActive = 1500 * (1.55 - 1.0) = 1500 * 0.55 = 825
      // 800 < baseActive 825 -> baseActive 825
      // tef = (1500 + 825) * 0.1 = 232.5
      // Total = 1500 + 825 + 232.5 = 2557.5
      expect(target, 2557.5);
    });

    test(
      'calculates correct target when tracked energy exceeds baseActive',
      () async {
        mockDataSource.mockBmr = 1500.0;
        mockDataSource.mockActiveEnergy = 1000.0;

        final container = ProviderContainer(
          overrides: [
            healthPermissionProvider.overrideWith(
              () => MockHealthPermissionNotifier(),
            ),
            healthDataSourceProvider.overrideWithValue(mockDataSource),
            settingsProvider.overrideWith(
              () => MockSettingsNotifier(
                UserSettings(
                  birthYear: 1990,
                  height: 1.75,
                  weight: 75.0,
                  activityLevel: ActivityLevel.moderatelyActive,
                ),
              ),
            ),
          ],
        );

        final target = await container.read(dailyEnergyTargetProvider.future);
        expect(target, 2750.0);
      },
    );

    test('Mifflin-St Jeor wenn Geschlecht + live Gewicht vorhanden', () async {
      mockDataSource.mockActiveEnergy = 800.0;

      final container = ProviderContainer(
        overrides: [
          healthPermissionProvider.overrideWith(
            () => MockHealthPermissionNotifier(),
          ),
          healthDataSourceProvider.overrideWithValue(mockDataSource),
          settingsProvider.overrideWith(
            () => MockSettingsNotifier(
              UserSettings(
                birthYear: DateTime.now().year - 36,
                height: 1.80,
                gender: Gender.male,
                activityLevel: ActivityLevel.moderatelyActive,
              ),
            ),
          ),
          bodyWeightProvider.overrideWith(
            (ref) => Future.value(VitalDataResult.real([80.0])),
          ),
        ],
      );

      final target = await container.read(dailyEnergyTargetProvider.future);
      // BMR = 10*80 + 6.25*180 - 5*36 + 5 = 1750
      // baseActive = 1750 * 0.55 = 962.5; gemessen 800 < 962.5 -> 962.5
      // tef = (1750 + 962.5) * 0.1 = 271.25
      expect(target, closeTo(1750 + 962.5 + 271.25, 0.001));
    });

    test('uses fallback BMR when health returns 0', () async {
      mockDataSource.mockBmr = 0.0;
      mockDataSource.mockActiveEnergy = 500.0;

      final container = ProviderContainer(
        overrides: [
          healthPermissionProvider.overrideWith(
            () => MockHealthPermissionNotifier(),
          ),
          healthDataSourceProvider.overrideWithValue(mockDataSource),
          settingsProvider.overrideWith(
            () => MockSettingsNotifier(
              UserSettings(
                birthYear: 1990,
                height: 1.75,
                weight: 75.0,
                activityLevel: ActivityLevel.sedentary,
              ),
            ),
          ),
        ],
      );

      final target = await container.read(dailyEnergyTargetProvider.future);
      expect(target, 2530.0);
    });
  });
}
