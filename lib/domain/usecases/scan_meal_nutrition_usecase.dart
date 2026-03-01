import '../entities/meal_nutrition.dart';
import '../repositories/ai_repository.dart';

class ScanMealNutritionUseCase {
  final AiRepository aiRepository;

  ScanMealNutritionUseCase(this.aiRepository);

  Future<MealNutrition> execute(String imagePath) async {
    return aiRepository.scanMealNutrition(imagePath);
  }
}
