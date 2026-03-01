import '../repositories/ai_repository.dart';
import '../repositories/health_repository.dart';

class GetVitalTrendsUseCase {
  final HealthRepository healthRepository;
  final AiRepository aiRepository;

  GetVitalTrendsUseCase(this.healthRepository, this.aiRepository);

  Future<String> execute(String vitalType) async {
    final now = DateTime.now();
    final oneWeekAgo = now.subtract(const Duration(days: 7));
    final twoWeeksAgo = now.subtract(const Duration(days: 14));

    final currentWeekData = await healthRepository.getVitalData(
      oneWeekAgo,
      now,
      vitalType,
    );
    final previousWeekData = await healthRepository.getVitalData(
      twoWeeksAgo,
      oneWeekAgo,
      vitalType,
    );

    return aiRepository.analyzeTrends(currentWeekData, previousWeekData);
  }
}
