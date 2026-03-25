import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/core/providers/nutrition_provider.dart';
import 'package:vitrends_ai/core/providers/heart_rate_provider.dart';
import 'package:vitrends_ai/core/providers/settings_provider.dart';
import 'package:vitrends_ai/domain/repositories/health_repository.dart';
import 'package:vitrends_ai/domain/entities/vital_data.dart';
import 'package:vitrends_ai/domain/entities/daily_nutrition.dart';
import 'package:health/health.dart';
import 'package:vitrends_ai/domain/models/nutrition_result.dart';
import 'package:vitrends_ai/core/providers/health_permission_provider.dart';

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
      // usedActiveEnergy = 800 (since > 0, we take health data directly per user request)
      // tef = (1500 + 800) * 0.1 = 230.0
      // Total = 1500 + 800 + 230.0 = 2530.0
      expect(target, 2530.0);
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
