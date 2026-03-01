import 'package:json_annotation/json_annotation.dart';

part 'meal_nutrition.g.dart';

@JsonSerializable()
class MealNutrition {
  final String name;
  final int calories;
  final double proteinGrams;
  final double fatGrams;
  final double carbsGrams;
  final double magnesiumMg;

  const MealNutrition({
    required this.name,
    required this.calories,
    required this.proteinGrams,
    required this.fatGrams,
    required this.carbsGrams,
    required this.magnesiumMg,
  });

  factory MealNutrition.fromJson(Map<String, dynamic> json) =>
      _$MealNutritionFromJson(json);

  Map<String, dynamic> toJson() => _$MealNutritionToJson(this);
}
