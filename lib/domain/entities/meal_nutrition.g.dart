// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_nutrition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MealNutrition _$MealNutritionFromJson(Map<String, dynamic> json) =>
    MealNutrition(
      name: json['name'] as String,
      calories: (json['calories'] as num).toInt(),
      proteinGrams: (json['proteinGrams'] as num).toDouble(),
      fatGrams: (json['fatGrams'] as num).toDouble(),
      carbsGrams: (json['carbsGrams'] as num).toDouble(),
      magnesiumMg: (json['magnesiumMg'] as num).toDouble(),
      isMainMeal: json['isMainMeal'] as bool,
    );

Map<String, dynamic> _$MealNutritionToJson(MealNutrition instance) =>
    <String, dynamic>{
      'name': instance.name,
      'calories': instance.calories,
      'proteinGrams': instance.proteinGrams,
      'fatGrams': instance.fatGrams,
      'carbsGrams': instance.carbsGrams,
      'magnesiumMg': instance.magnesiumMg,
      'isMainMeal': instance.isMainMeal,
    };
