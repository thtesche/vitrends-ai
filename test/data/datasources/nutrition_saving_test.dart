import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vitrends_ai/data/datasources/local_health_datasource.dart';
import 'package:vitrends_ai/domain/models/nutrition_result.dart';

class MockHealth extends Mock implements Health {}

void main() {
  late MockHealth mockHealth;
  late LocalHealthDataSource dataSource;

  setUpAll(() {
    // Register fallback values for mocktail
    registerFallbackValue(MealType.UNKNOWN);
    registerFallbackValue(RecordingMethod.manual);
    registerFallbackValue(HealthDataType.NUTRITION);
    registerFallbackValue(DateTime.now());
    registerFallbackValue(RecordingMethod.active);
  });

  setUp(() {
    mockHealth = MockHealth();
    dataSource = LocalHealthDataSource(health: mockHealth);
  });

  group('Nutrition Saving Flow Tests', () {
    test(
      'AI Response -> NutritionResult -> saveNutritionData (mg to g conversion)',
      () async {
        // 1. Mock the AI Response JSON (as defined in our AI prompt)
        const aiJsonResponse = '''
      {
        "name": "Power Bowl",
        "kcal": 450.0,
        "protein": 30.0,
        "fat": 20.0,
        "carbs": 35.0,
        "calcium": 60.0,
        "cholesterol": 200.0,
        "dietaryFiber": 5.0,
        "iron": 3.0,
        "potassium": 400.0,
        "saturatedFat": 4.0,
        "sugar": 8.0,
        "vitaminA": 500.0,
        "vitaminC": 80.0,
        "vitaminD": 10.0,
        "vitaminE": 3.0,
        "vitaminB12": 2.0,
        "vitaminB6": 0.5,
        "vitaminK": 100.0,
        "zinc": 2.0,
        "caffeine": 50.0,
        "isMainMeal": true
      }
      ''';

        final jsonMap = jsonDecode(aiJsonResponse);
        final result = NutritionResult.fromJson(jsonMap);

        // 2. Mock Health Permissions
        when(
          () => mockHealth.hasPermissions(
            any(),
            permissions: any(named: 'permissions'),
          ),
        ).thenAnswer((_) async => true);

        // 3. Mock writeMeal
        when(
          () => mockHealth.writeMeal(
            mealType: any(named: 'mealType'),
            recordingMethod: any(named: 'recordingMethod'),
            startTime: any(named: 'startTime'),
            endTime: any(named: 'endTime'),
            name: any(named: 'name'),
            caloriesConsumed: any(named: 'caloriesConsumed'),
            carbohydrates: any(named: 'carbohydrates'),
            protein: any(named: 'protein'),
            fatTotal: any(named: 'fatTotal'),
            fatSaturated: any(named: 'fatSaturated'),
            fiber: any(named: 'fiber'),
            sugar: any(named: 'sugar'),
            calcium: any(named: 'calcium'),
            cholesterol: any(named: 'cholesterol'),
            iron: any(named: 'iron'),
            potassium: any(named: 'potassium'),
            zinc: any(named: 'zinc'),
            vitaminA: any(named: 'vitaminA'),
            vitaminC: any(named: 'vitaminC'),
            vitaminD: any(named: 'vitaminD'),
            vitaminE: any(named: 'vitaminE'),
            vitaminK: any(named: 'vitaminK'),
            b6Pyridoxine: any(named: 'b6Pyridoxine'),
            b12Cobalamin: any(named: 'b12Cobalamin'),
            caffeine: any(named: 'caffeine'),
            b1Thiamin: any(named: 'b1Thiamin'),
            b2Riboflavin: any(named: 'b2Riboflavin'),
            b3Niacin: any(named: 'b3Niacin'),
            b5PantothenicAcid: any(named: 'b5PantothenicAcid'),
            b7Biotin: any(named: 'b7Biotin'),
            b9Folate: any(named: 'b9Folate'),
            chloride: any(named: 'chloride'),
            chromium: any(named: 'chromium'),
            copper: any(named: 'copper'),
            fatMonounsaturated: any(named: 'fatMonounsaturated'),
            fatPolyunsaturated: any(named: 'fatPolyunsaturated'),
            fatTransMonoenoic: any(named: 'fatTransMonoenoic'),
            fatUnsaturated: any(named: 'fatUnsaturated'),
            iodine: any(named: 'iodine'),
            magnesium: any(named: 'magnesium'),
            manganese: any(named: 'manganese'),
            molybdenum: any(named: 'molybdenum'),
            phosphorus: any(named: 'phosphorus'),
            selenium: any(named: 'selenium'),
            sodium: any(named: 'sodium'),
            water: any(named: 'water'),
          ),
        ).thenAnswer((_) async => true);

        // 4. Run the saving logic
        await dataSource.saveNutritionData(result);

        // 5. Verify writeMeal was called with CORRECTLY CONVERTED values
        // Formula: value_in_mg / 1000 = value_in_g
        verify(
          () => mockHealth.writeMeal(
            mealType: MealType.SNACK,
            recordingMethod: any(named: 'recordingMethod'),
            startTime: any(named: 'startTime'),
            endTime: any(named: 'endTime'),
            name: "Power Bowl",
            caloriesConsumed: 450.0, // kcal stays same
            carbohydrates: 35.0, // g stays same
            protein: 30.0, // g stays same
            fatTotal: 20.0, // g stays same
            fatSaturated: 4.0, // g stays same
            fiber: 5.0, // g stays same
            sugar: 8.0, // g stays same
            // Conversions:
            calcium: 60.0 / 1000.0, // 0.06
            cholesterol: 200.0 / 1000.0, // 0.2
            iron: 3.0 / 1000.0, // 0.003
            potassium: 400.0 / 1000.0, // 0.4
            zinc: 2.0 / 1000.0, // 0.002
            vitaminA: 500.0 / 1000.0, // 0.5
            vitaminC: 80.0 / 1000.0, // 0.08
            vitaminD: 10.0 / 1000.0, // 0.01
            vitaminE: 3.0 / 1000.0, // 0.003
            vitaminK: 100.0 / 1000.0, // 0.1
            b6Pyridoxine: 0.5 / 1000.0, // 0.0005
            b12Cobalamin: 2.0 / 1000.0, // 0.002
            caffeine: 50.0 / 1000.0, // 0.05
            // Added micronutrients (all 0 in this test case except what's mocked above)
            magnesium: 0.0,
            b1Thiamin: 0.0,
            b2Riboflavin: 0.0,
            b3Niacin: 0.0,
            b5PantothenicAcid: 0.0,
            b7Biotin: 0.0,
            b9Folate: 0.0,
            chloride: 0.0,
            chromium: 0.0,
            copper: 0.0,
            fatMonounsaturated: null,
            fatPolyunsaturated: null,
            fatTransMonoenoic: null,
            fatUnsaturated: null,
            iodine: 0.0,
            manganese: 0.0,
            molybdenum: 0.0,
            phosphorus: 0.0,
            selenium: 0.0,
            sodium: 0.0,
            water: 0.0,
          ),
        ).called(1);
      },
    );

    test('Permissions handling - Android vs iOS', () async {
      // Test Android logic
      // Note: We can't easily change Platform.isAndroid at runtime without more complexity,
      // but we can verify the 'types' list passed to hasPermissions.

      when(
        () => mockHealth.hasPermissions(
          any(),
          permissions: any(named: 'permissions'),
        ),
      ).thenAnswer((_) async => true);

      when(
        () => mockHealth.writeMeal(
          mealType: any(named: 'mealType'),
          recordingMethod: any(named: 'recordingMethod'),
          startTime: any(named: 'startTime'),
          endTime: any(named: 'endTime'),
          name: any(named: 'name'),
          caloriesConsumed: any(named: 'caloriesConsumed'),
          carbohydrates: any(named: 'carbohydrates'),
          protein: any(named: 'protein'),
          fatTotal: any(named: 'fatTotal'),
          fatSaturated: any(named: 'fatSaturated'),
          fiber: any(named: 'fiber'),
          sugar: any(named: 'sugar'),
          calcium: any(named: 'calcium'),
          cholesterol: any(named: 'cholesterol'),
          iron: any(named: 'iron'),
          potassium: any(named: 'potassium'),
          zinc: any(named: 'zinc'),
          vitaminA: any(named: 'vitaminA'),
          vitaminC: any(named: 'vitaminC'),
          vitaminD: any(named: 'vitaminD'),
          vitaminE: any(named: 'vitaminE'),
          vitaminK: any(named: 'vitaminK'),
          b6Pyridoxine: any(named: 'b6Pyridoxine'),
          b12Cobalamin: any(named: 'b12Cobalamin'),
          caffeine: any(named: 'caffeine'),
          b1Thiamin: any(named: 'b1Thiamin'),
          b2Riboflavin: any(named: 'b2Riboflavin'),
          b3Niacin: any(named: 'b3Niacin'),
          b5PantothenicAcid: any(named: 'b5PantothenicAcid'),
          b7Biotin: any(named: 'b7Biotin'),
          b9Folate: any(named: 'b9Folate'),
          chloride: any(named: 'chloride'),
          chromium: any(named: 'chromium'),
          copper: any(named: 'copper'),
          fatMonounsaturated: any(named: 'fatMonounsaturated'),
          fatPolyunsaturated: any(named: 'fatPolyunsaturated'),
          fatTransMonoenoic: any(named: 'fatTransMonoenoic'),
          fatUnsaturated: any(named: 'fatUnsaturated'),
          iodine: any(named: 'iodine'),
          magnesium: any(named: 'magnesium'),
          manganese: any(named: 'manganese'),
          molybdenum: any(named: 'molybdenum'),
          phosphorus: any(named: 'phosphorus'),
          selenium: any(named: 'selenium'),
          sodium: any(named: 'sodium'),
          water: any(named: 'water'),
        ),
      ).thenAnswer((_) async => true);

      final result = NutritionResult(
        name: "Test",
        kcal: 100,
        protein: 10,
        fat: 5,
        carbs: 10,
        isMainMeal: false,
      );
      await dataSource.saveNutritionData(result);

      // Verify that hasPermissions was called with either NUTRITION (Android) or individual types (iOS)
      final capturedTypes =
          verify(
                () => mockHealth.hasPermissions(
                  captureAny(),
                  permissions: any(named: 'permissions'),
                ),
              ).captured.first
              as List<HealthDataType>;

      if (Platform.isAndroid) {
        expect(capturedTypes, contains(HealthDataType.NUTRITION));
      } else if (Platform.isIOS) {
        expect(capturedTypes, contains(HealthDataType.DIETARY_ENERGY_CONSUMED));
        expect(capturedTypes.length, greaterThan(1));
      }
    });
  });
}
