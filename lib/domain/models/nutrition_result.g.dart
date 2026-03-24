// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NutritionResult _$NutritionResultFromJson(Map<String, dynamic> json) =>
    NutritionResult(
      name: json['name'] as String,
      kcal: (json['kcal'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      calcium: (json['calcium'] as num?)?.toDouble(),
      cholesterol: (json['cholesterol'] as num?)?.toDouble(),
      dietaryFiber: (json['dietaryFiber'] as num?)?.toDouble(),
      iron: (json['iron'] as num?)?.toDouble(),
      potassium: (json['potassium'] as num?)?.toDouble(),
      saturatedFat: (json['saturatedFat'] as num?)?.toDouble(),
      sugar: (json['sugar'] as num?)?.toDouble(),
      vitaminA: (json['vitaminA'] as num?)?.toDouble(),
      vitaminC: (json['vitaminC'] as num?)?.toDouble(),
      vitaminD: (json['vitaminD'] as num?)?.toDouble(),
      vitaminE: (json['vitaminE'] as num?)?.toDouble(),
      vitaminB12: (json['vitaminB12'] as num?)?.toDouble(),
      vitaminB6: (json['vitaminB6'] as num?)?.toDouble(),
      vitaminK: (json['vitaminK'] as num?)?.toDouble(),
      zinc: (json['zinc'] as num?)?.toDouble(),
      caffeine: (json['caffeine'] as num?)?.toDouble(),
      water: (json['water'] as num?)?.toDouble(),
      isMainMeal: json['isMainMeal'] as bool,
      hasProcessed: json['hasProcessed'] as bool? ?? false,
    );

Map<String, dynamic> _$NutritionResultToJson(NutritionResult instance) =>
    <String, dynamic>{
      'name': instance.name,
      'kcal': instance.kcal,
      'protein': instance.protein,
      'fat': instance.fat,
      'carbs': instance.carbs,
      'calcium': instance.calcium,
      'cholesterol': instance.cholesterol,
      'dietaryFiber': instance.dietaryFiber,
      'iron': instance.iron,
      'potassium': instance.potassium,
      'saturatedFat': instance.saturatedFat,
      'sugar': instance.sugar,
      'vitaminA': instance.vitaminA,
      'vitaminC': instance.vitaminC,
      'vitaminD': instance.vitaminD,
      'vitaminE': instance.vitaminE,
      'vitaminB12': instance.vitaminB12,
      'vitaminB6': instance.vitaminB6,
      'vitaminK': instance.vitaminK,
      'zinc': instance.zinc,
      'caffeine': instance.caffeine,
      'water': instance.water,
      'isMainMeal': instance.isMainMeal,
      'hasProcessed': instance.hasProcessed,
    };
