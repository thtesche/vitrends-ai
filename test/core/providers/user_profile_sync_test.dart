import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/core/providers/user_profile_provider.dart';
import 'package:vitrends_ai/core/providers/heart_rate_provider.dart';
import 'package:vitrends_ai/domain/entities/vital_data.dart';
import 'package:vitrends_ai/domain/repositories/health_repository.dart';
import 'package:vitrends_ai/domain/entities/daily_nutrition.dart';
import 'package:vitrends_ai/domain/entities/eaten_meal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:vitrends_ai/domain/models/nutrition_result.dart';

class MockHealthDataSource implements HealthRepository {
  List<VitalData> mockData = [];

  @override
  Future<List<VitalData>> getVitalData(
    DateTime start,
    DateTime end,
    String type, {
    List<HealthDataType>? types,
  }) async {
    return mockData;
  }

  @override
  Future<List<DailyNutrition>> getDailyNutrition(
    DateTime start,
    DateTime end,
  ) async {
    return [];
  }

  @override
  Future<double> getLatestBMR() async => 1600.0;

  @override
  Future<double> getActiveEnergyBurnedToday() async => 400.0;

  @override
  Future<Map<DateTime, double>> getHistoricalActiveEnergyBurned(
    DateTime start,
    DateTime end,
  ) async => {};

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

void main() {
  group('UserProfileSyncProvider Tests', () {
    late MockHealthDataSource mockDataSource;
    late ProviderContainer container;

    setUp(() {
      mockDataSource = MockHealthDataSource();
      container = ProviderContainer(
        overrides: [healthDataSourceProvider.overrideWithValue(mockDataSource)],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test(
      'syncFromHealth picks the latest height and weight from the last 10 days',
      () async {
        final now = DateTime.now();

        mockDataSource.mockData = [
          // Older weight (5 days ago)
          VitalData(
            id: '1',
            type: HealthDataType.WEIGHT.name,
            value: 80.0,
            unit: 'kg',
            timestamp: now.subtract(const Duration(days: 5)),
          ),
          // Newer weight (2 days ago) - SHOULD BE PICKED
          VitalData(
            id: '2',
            type: HealthDataType.WEIGHT.name,
            value: 78.5,
            unit: 'kg',
            timestamp: now.subtract(const Duration(days: 2)),
          ),
          // Height (1 day ago)
          VitalData(
            id: '3',
            type: HealthDataType.HEIGHT.name,
            value: 1.82,
            unit: 'cm',
            timestamp: now.subtract(const Duration(days: 1)),
          ),
        ];

        final syncFn = container.read(userProfileSyncProvider);
        final result = await syncFn();

        expect(result.weight, 78.5);
        expect(result.height, 1.82);
      },
    );

    test('syncFromHealth returns data even if older than 10 days', () async {
      final now = DateTime.now();

      mockDataSource.mockData = [
        // Old weight (15 days ago) - should now be picked
        VitalData(
          id: 'old_1',
          type: HealthDataType.WEIGHT.name,
          value: 77.0,
          unit: 'kg',
          timestamp: now.subtract(const Duration(days: 15)),
        ),
      ];

      final syncFn = container.read(userProfileSyncProvider);
      final result = await syncFn();

      expect(result.weight, 77.0);
    });
  });
}
