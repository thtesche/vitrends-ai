class HydrationCalculatorService {
  /// Calculates the dynamic hydration goal based on weight, protein intake, and activity.
  ///
  /// 1. Baseline: weight * 35 ml
  /// 2. Urea Clearance (Protein):
  ///    - Baseline allowance: weight * 1.2g
  ///    - If current protein > allowance: (current - allowance) * 8 ml extra
  /// 3. Activity: 1 ml per 1 kcal active energy
  double calculateDynamicGoal({
    required double weight,
    required double currentProteinDaily,
    required double averageProtein7Days,
    required double activeCalories,
  }) {
    // 1. Baseline
    double goal = weight * 35;

    // 2. Protein Logic (Urea Clearance)
    // Use current if available ( > 5g to avoid noise), otherwise use 7-day average as smoothing factor
    final protein = currentProteinDaily > 5.0
        ? currentProteinDaily
        : averageProtein7Days;
    final proteinAllowance = weight * 1.2;
    final excess = protein - proteinAllowance;

    if (excess > 0) {
      goal += excess * 8;
    }

    // 3. Activity Integration
    goal += activeCalories * 1.0;

    return goal;
  }
}
