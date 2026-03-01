import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal_nutrition.freezed.dart';
part 'meal_nutrition.g.dart';

@freezed
class MealNutrition with _$MealNutrition {
  const MealNutrition._();

  const factory MealNutrition({
    required String name,
    required int calories,
    required double proteinGrams,
    required double fatGrams,
    required double carbsGrams,
    required double magnesiumMg,
  }) = _MealNutrition;

  factory MealNutrition.fromJson(Map<String, dynamic> json) =>
      _$MealNutritionFromJson(json);
}
