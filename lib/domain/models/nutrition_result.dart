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
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? aiSource;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final Duration? analysisDuration;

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
    this.aiSource,
    this.analysisDuration,
  });

  factory NutritionResult.fromJson(Map<String, dynamic> json) =>
      _$NutritionResultFromJson(json);

  Map<String, dynamic> toJson() => _$NutritionResultToJson(this);

  NutritionResult copyWith({
    String? name,
    double? kcal,
    double? protein,
    double? fat,
    double? carbs,
    double? calcium,
    double? cholesterol,
    double? dietaryFiber,
    double? iron,
    double? potassium,
    double? saturatedFat,
    double? sugar,
    double? vitaminA,
    double? vitaminC,
    double? vitaminD,
    double? vitaminE,
    double? vitaminB12,
    double? vitaminB6,
    double? vitaminK,
    double? zinc,
    double? caffeine,
    double? water,
    double? vitaminB1,
    double? vitaminB2,
    double? vitaminB3,
    double? vitaminB5,
    double? biotin,
    double? folate,
    double? magnesium,
    double? manganese,
    double? phosphorus,
    double? iodine,
    double? selenium,
    double? copper,
    double? chloride,
    double? chromium,
    double? molybdenum,
    double? monounsaturatedFat,
    double? polyunsaturatedFat,
    double? transFat,
    double? unsaturatedFat,
    double? sodium,
    bool? isMainMeal,
    bool? hasProcessed,
    String? aiSource,
    Duration? analysisDuration,
  }) {
    return NutritionResult(
      name: name ?? this.name,
      kcal: kcal ?? this.kcal,
      protein: protein ?? this.protein,
      fat: fat ?? this.fat,
      carbs: carbs ?? this.carbs,
      calcium: calcium ?? this.calcium,
      cholesterol: cholesterol ?? this.cholesterol,
      dietaryFiber: dietaryFiber ?? this.dietaryFiber,
      iron: iron ?? this.iron,
      potassium: potassium ?? this.potassium,
      saturatedFat: saturatedFat ?? this.saturatedFat,
      sugar: sugar ?? this.sugar,
      vitaminA: vitaminA ?? this.vitaminA,
      vitaminC: vitaminC ?? this.vitaminC,
      vitaminD: vitaminD ?? this.vitaminD,
      vitaminE: vitaminE ?? this.vitaminE,
      vitaminB12: vitaminB12 ?? this.vitaminB12,
      vitaminB6: vitaminB6 ?? this.vitaminB6,
      vitaminK: vitaminK ?? this.vitaminK,
      zinc: zinc ?? this.zinc,
      caffeine: caffeine ?? this.caffeine,
      water: water ?? this.water,
      vitaminB1: vitaminB1 ?? this.vitaminB1,
      vitaminB2: vitaminB2 ?? this.vitaminB2,
      vitaminB3: vitaminB3 ?? this.vitaminB3,
      vitaminB5: vitaminB5 ?? this.vitaminB5,
      biotin: biotin ?? this.biotin,
      folate: folate ?? this.folate,
      magnesium: magnesium ?? this.magnesium,
      manganese: manganese ?? this.manganese,
      phosphorus: phosphorus ?? this.phosphorus,
      iodine: iodine ?? this.iodine,
      selenium: selenium ?? this.selenium,
      copper: copper ?? this.copper,
      chloride: chloride ?? this.chloride,
      chromium: chromium ?? this.chromium,
      molybdenum: molybdenum ?? this.molybdenum,
      monounsaturatedFat: monounsaturatedFat ?? this.monounsaturatedFat,
      polyunsaturatedFat: polyunsaturatedFat ?? this.polyunsaturatedFat,
      transFat: transFat ?? this.transFat,
      unsaturatedFat: unsaturatedFat ?? this.unsaturatedFat,
      sodium: sodium ?? this.sodium,
      isMainMeal: isMainMeal ?? this.isMainMeal,
      hasProcessed: hasProcessed ?? this.hasProcessed,
      aiSource: aiSource ?? this.aiSource,
      analysisDuration: analysisDuration ?? this.analysisDuration,
    );
  }
}
