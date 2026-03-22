class MacroGoalRanges {
  final double minCarbsPct;
  final double maxCarbsPct;
  final double minProteinPct;
  final double maxProteinPct;
  final double minFatPct;
  final double maxFatPct;

  MacroGoalRanges({
    required this.minCarbsPct,
    required this.maxCarbsPct,
    required this.minProteinPct,
    required this.maxProteinPct,
    required this.minFatPct,
    required this.maxFatPct,
  });
}

class AiGoalService {
  Future<MacroGoalRanges> getOptimalMacroRanges() async {
    // TODO: Zukünftiger Ausbau: KI-gestützte Berechnung basierend auf
    // Gewicht, Körperfettanteil und sportlicher Aktivität.
    // Vorerst geben wir statische Dummy-Ziele zurück.
    return MacroGoalRanges(
      minFatPct: 20.0,
      maxFatPct: 35.0,
      minProteinPct: 15.0,
      maxProteinPct: 25.0,
      minCarbsPct: 45.0,
      maxCarbsPct: 65.0,
    );
  }
}
