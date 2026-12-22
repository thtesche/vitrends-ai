class DailyNutrition {
  final DateTime date;
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;
  final double magnesium;
  final double calcium;
  final double vitaminD; // µg
  final double water;

  const DailyNutrition({
    required this.date,
    this.kcal = 0.0,
    this.protein = 0.0,
    this.carbs = 0.0,
    this.fat = 0.0,
    this.magnesium = 0.0,
    this.calcium = 0.0,
    this.vitaminD = 0.0,
    this.water = 0.0,
  });

  DailyNutrition copyWith({
    DateTime? date,
    double? kcal,
    double? protein,
    double? carbs,
    double? fat,
    double? magnesium,
    double? calcium,
    double? vitaminD,
    double? water,
  }) {
    return DailyNutrition(
      date: date ?? this.date,
      kcal: kcal ?? this.kcal,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      magnesium: magnesium ?? this.magnesium,
      calcium: calcium ?? this.calcium,
      vitaminD: vitaminD ?? this.vitaminD,
      water: water ?? this.water,
    );
  }

  factory DailyNutrition.fromJson(Map<String, dynamic> json) {
    return DailyNutrition(
      date: DateTime.parse(json['date'] as String),
      kcal: (json['kcal'] as num?)?.toDouble() ?? 0.0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
      magnesium: (json['magnesium'] as num?)?.toDouble() ?? 0.0,
      calcium: (json['calcium'] as num?)?.toDouble() ?? 0.0,
      vitaminD: (json['vitaminD'] as num?)?.toDouble() ?? 0.0,
      water: (json['water'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'kcal': kcal,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'magnesium': magnesium,
      'calcium': calcium,
      'vitaminD': vitaminD,
      'water': water,
    };
  }
}
