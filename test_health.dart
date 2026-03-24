import 'package:health/health.dart';

void main() {
  print(
    HealthDataType.values
        .map((e) => e.toString())
        .where((e) => e.contains("CALORIE"))
        .toList(),
  );
}
