import '../entities/health_report.dart';
import '../repositories/ai_repository.dart';
import '../repositories/health_repository.dart';

class GenerateHealthReportUseCase {
  final HealthRepository healthRepository;
  final AiRepository aiRepository;

  GenerateHealthReportUseCase(this.healthRepository, this.aiRepository);

  Future<HealthReport> execute() async {
    final now = DateTime.now();
    final oneWeekAgo = now.subtract(const Duration(days: 7));
    
    final data = await healthRepository.getVitalData(oneWeekAgo, now, 'all');

    return aiRepository.generateHealthReport(data);
  }
}
