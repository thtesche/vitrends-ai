import 'package:json_annotation/json_annotation.dart';

part 'nutrition_result.g.dart';

@JsonSerializable()
class NutritionResult {
  final String name;
  final double kcal; // Energy
  final double protein;
  final double fat; // Total Fat
  final double carbs; // Total Carbohydrate
  final double? calcium;
  final double? cholesterol;
  final double? dietaryFiber;
  final double? iron;
  final double? potassium;
  final double? saturatedFat;
  final double? sugar;
  final double? vitaminA;
  final double? vitaminC;
  final double? vitaminD;
  final double? vitaminE;
  final double? vitaminB12;
  final double? vitaminB6;
  final double? vitaminK;
  final double? zinc;

  const NutritionResult({
    required this.name,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.calcium,
    this.cholesterol,
    this.dietaryFiber,
    this.iron,
    this.potassium,
    this.saturatedFat,
    this.sugar,
    this.vitaminA,
    this.vitaminC,
    this.vitaminD,
    this.vitaminE,
    this.vitaminB12,
    this.vitaminB6,
    this.vitaminK,
    this.zinc,
  });

  factory NutritionResult.fromJson(Map<String, dynamic> json) =>
      _$NutritionResultFromJson(json);

  Map<String, dynamic> toJson() => _$NutritionResultToJson(this);
}
