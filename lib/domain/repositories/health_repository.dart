import 'package:health/health.dart';

import '../entities/vital_data.dart';
import '../entities/daily_nutrition.dart';
import '../models/nutrition_result.dart';

abstract class HealthRepository {
  Future<List<VitalData>> getVitalData(
    DateTime start,
    DateTime end,
    String type, {
    List<HealthDataType>? types,
  });

  Future<List<DailyNutrition>> getDailyNutrition(DateTime start, DateTime end);

  Future<double> getLatestBMR();
  Future<double> getActiveEnergyBurnedToday();
  Future<Map<DateTime, double>> getHistoricalActiveEnergyBurned(
    DateTime start,
    DateTime end,
  );
  Future<void> recordWaterIntake(double liters, {DateTime? date});
  Future<void> saveNutritionData(NutritionResult result, {DateTime? date});
  Future<bool> hasHighIntensityWorkoutToday();
}
