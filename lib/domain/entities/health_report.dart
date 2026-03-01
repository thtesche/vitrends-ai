class HealthReport {
  final String summary;
  final List<String> insights;
  final DateTime generatedAt;

  const HealthReport({
    required this.summary,
    required this.insights,
    required this.generatedAt,
  });

  factory HealthReport.fromJson(Map<String, dynamic> json) => HealthReport(
        summary: json['summary'] as String,
        insights: List<String>.from(json['insights'] as List),
        generatedAt: DateTime.parse(json['generatedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'summary': summary,
        'insights': insights,
        'generatedAt': generatedAt.toIso8601String(),
      };
}
