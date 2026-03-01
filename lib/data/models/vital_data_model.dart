class VitalDataModel {
  int id = 0;
  late String vitalId;
  late String type;
  late double value;
  late String unit;
  late DateTime timestamp;

  VitalDataModel();

  VitalDataModel.create({
    required this.vitalId,
    required this.type,
    required this.value,
    required this.unit,
    required this.timestamp,
  });
}
