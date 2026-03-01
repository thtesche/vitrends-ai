class VitalData {
  final String id;
  final String type; // e.g., 'heart_rate', 'steps', 'sleep'
  final double value;
  final String unit;
  final DateTime timestamp;

  const VitalData({
    required this.id,
    required this.type,
    required this.value,
    required this.unit,
    required this.timestamp,
  });

  factory VitalData.fromJson(Map<String, dynamic> json) => VitalData(
        id: json['id'] as String,
        type: json['type'] as String,
        value: (json['value'] as num).toDouble(),
        unit: json['unit'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'value': value,
        'unit': unit,
        'timestamp': timestamp.toIso8601String(),
      };
}
