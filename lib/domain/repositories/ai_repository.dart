import '../entities/health_report.dart';
import '../entities/meal_nutrition.dart';
import '../entities/vital_data.dart';

abstract class AiRepository {
  Future<String> analyzeTrends(
    List<VitalData> currentWeek,
    List<VitalData> previousWeek,
  );
  Future<HealthReport> generateHealthReport(List<VitalData> data);
  Future<MealNutrition> scanMealNutrition(String imagePath);
}
