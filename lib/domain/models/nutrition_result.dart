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
  final double? vitaminB1; // mg
  final double? vitaminB2; // mg
  final double? vitaminB3; // mg
  final double? vitaminB5; // mg
  final double? biotin; // µg
  final double? folate; // µg
  final double? magnesium; // mg
  final double? manganese; // mg
  final double? phosphorus; // mg
  final double? iodine; // µg
  final double? selenium; // µg
  final double? copper; // mg
  final double? chloride; // mg
  final double? chromium; // µg
  final double? molybdenum; // µg
  final double? monounsaturatedFat; // g
  final double? polyunsaturatedFat; // g
  final double? transFat; // g
  final double? unsaturatedFat; // g
  final double? sodium; // mg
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
    this.vitaminB1,
    this.vitaminB2,
    this.vitaminB3,
    this.vitaminB5,
    this.biotin,
    this.folate,
    this.magnesium,
    this.manganese,
    this.phosphorus,
    this.iodine,
    this.selenium,
    this.copper,
    this.chloride,
    this.chromium,
    this.molybdenum,
    this.monounsaturatedFat,
    this.polyunsaturatedFat,
    this.transFat,
    this.unsaturatedFat,
    this.sodium,
    required this.isMainMeal,
    this.hasProcessed = false,
  });

  factory NutritionResult.fromJson(Map<String, dynamic> json) =>
      _$NutritionResultFromJson(json);

  Map<String, dynamic> toJson() => _$NutritionResultToJson(this);
}
