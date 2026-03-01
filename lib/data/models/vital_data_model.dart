import 'package:isar/isar.dart';

part 'vital_data_model.g.dart';

@collection
class VitalDataModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String vitalId;

  late String type;
  late double value;
  late String unit;
  
  @Index()
  late DateTime timestamp;
}
