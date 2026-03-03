class VitalData {
  final String id;
  final String type; // e.g., 'heart_rate', 'steps', 'sleep'
  final double value;
  final String unit;
  final DateTime timestamp; // Often represents the start time
  final DateTime? endDate; // Used for durations like sleep sessions

  const VitalData({
    required this.id,
    required this.type,
    required this.value,
    required this.unit,
    required this.timestamp,
    this.endDate,
  });

  factory VitalData.fromJson(Map<String, dynamic> json) => VitalData(
    id: json['id'] as String,
    type: json['type'] as String,
    value: (json['value'] as num).toDouble(),
    unit: json['unit'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    endDate: json['endDate'] != null
        ? DateTime.parse(json['endDate'] as String)
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'value': value,
    'unit': unit,
    'timestamp': timestamp.toIso8601String(),
    if (endDate != null) 'endDate': endDate!.toIso8601String(),
  };
}
