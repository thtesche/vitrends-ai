import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/core/services/hydration_calculator_service.dart';

void main() {
  final service = HydrationCalculatorService();

  group('HydrationCalculatorService Tests', () {
    test('Calculates correct hydration for 80kg user with 80g protein', () {
      // Weight: 80kg
      // Protein: 80g
      // Baseline: 80 * 35 = 2800 ml
      // Protein Allowance: 80 * 1.2 = 96g
      // Excess: 80 - 96 = -16 -> 0
      // Active Calories: 0
      // Expected: 2800 ml
      final goal = service.calculateDynamicGoal(
        weight: 80,
        currentProteinDaily: 80,
        averageProtein7Days: 80,
        activeCalories: 0,
      );
      expect(goal, 2800.0);
    });

    test(
      'Calculates correct hydration for 80kg user with 160g protein (High Protein)',
      () {
        // Weight: 80kg
        // Protein: 160g
        // Baseline: 80 * 35 = 2800 ml
        // Protein Allowance: 80 * 1.2 = 96g
        // Excess: 160 - 96 = 64g
        // Extra Water: 64 * 8 = 512 ml
        // Active Calories: 0
        // Expected: 2800 + 512 = 3312 ml
        final goal = service.calculateDynamicGoal(
          weight: 80,
          currentProteinDaily: 160,
          averageProtein7Days: 160,
          activeCalories: 0,
        );
        expect(goal, 3312.0);
      },
    );

    test('Difference between 160g and 80g protein for 80kg user', () {
      final goalLow = service.calculateDynamicGoal(
        weight: 80,
        currentProteinDaily: 80,
        averageProtein7Days: 80,
        activeCalories: 0,
      );
      final goalHigh = service.calculateDynamicGoal(
        weight: 80,
        currentProteinDaily: 160,
        averageProtein7Days: 160,
        activeCalories: 0,
      );

      // High: 3312, Low: 2800. Diff = 512.
      // Note: User mentioned 640ml difference, but the 1.2x weight formula leads to 512ml
      // when one value is below the allowance (96g).
      // (160 - 80) * 8 would be 640, but that ignores the 1.2x weight threshold.
      expect(goalHigh - goalLow, 512.0);
    });

    test('Adds 1ml water per 1 kcal active energy', () {
      // 80kg, 80g protein, 500 kcal activity
      // Base: 2800
      // Activity: 500
      // Expected: 3300
      final goal = service.calculateDynamicGoal(
        weight: 80,
        currentProteinDaily: 80,
        averageProtein7Days: 80,
        activeCalories: 500,
      );
      expect(goal, 3300.0);
    });
  });
}
