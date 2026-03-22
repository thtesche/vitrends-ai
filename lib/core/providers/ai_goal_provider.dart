import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ai_goal_service.dart';

final aiGoalServiceProvider = Provider<AiGoalService>((ref) {
  return AiGoalService();
});

final macroGoalRangesProvider = FutureProvider<MacroGoalRanges>((ref) async {
  final service = ref.watch(aiGoalServiceProvider);
  return service.getOptimalMacroRanges();
});
