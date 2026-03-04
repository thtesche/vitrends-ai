import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vitrends_ai/core/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  group('SettingsNotifier Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    test('Initial build loads default values', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final settings = await container.read(settingsProvider.future);

      expect(settings.birthYear, 1990);
      expect(settings.height, 1.75);
      expect(settings.weight, 75.0);
      expect(settings.heartRateTarget, 60.0);
    });

    test('updateSettings persists values', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(settingsProvider.notifier);

      await notifier.updateSettings(
        birthYear: 1985,
        height: 1.80,
        weight: 82.5,
      );

      final settings = container.read(settingsProvider).value;
      expect(settings?.birthYear, 1985);
      expect(settings?.height, 1.80);
      expect(settings?.weight, 82.5);

      // Verify persistence by creating a new notifier/container
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('user_birth_year'), 1985);
      expect(prefs.getDouble('user_height'), 1.80);
      expect(prefs.getDouble('user_weight'), 82.5);
    });
  });
}
