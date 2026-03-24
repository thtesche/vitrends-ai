import 'package:json_annotation/json_annotation.dart';

part 'nutrition_result.g.dart';

@JsonSerializable()
class NutritionResult {
  final String name;
  final double kcal; // Energy
  final double protein; // g
  final double fat; // Total Fat (g)
  final double carbs; // Total Carbohydrate (g)
  final double? calcium; // mg
  final double? cholesterol; // mg
  final double? dietaryFiber; // g
  final double? iron; // mg
  final double? potassium; // mg
  final double? saturatedFat; // g
  final double? sugar; // g
  final double? vitaminA; // mg
  final double? vitaminC; // mg
  final double? vitaminD; // mg
  final double? vitaminE; // mg
  final double? vitaminB12; // mg
  final double? vitaminB6; // mg
  final double? vitaminK; // mg
  final double? zinc; // mg
  final double? caffeine; // mg
  final double? water; // ml
  final bool isMainMeal;
  final bool hasProcessed; // For internal usage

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
    this.caffeine,
    this.water,
    required this.isMainMeal,
    this.hasProcessed = false,
  });

  factory NutritionResult.fromJson(Map<String, dynamic> json) =>
      _$NutritionResultFromJson(json);

  Map<String, dynamic> toJson() => _$NutritionResultToJson(this);
}
