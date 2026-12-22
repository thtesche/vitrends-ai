import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/core/providers/settings_provider.dart';
import 'package:vitrends_ai/core/providers/user_profile_provider.dart';
import 'package:vitrends_ai/core/services/secure_key_store.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:vitrends_ai/presentation/pages/settings_page.dart';

Future<void> pumpSettingsPage(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'openai_base_url': 'https://api.example.com/v1',
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsProvider.overrideWith(
          () => SettingsNotifier(secureStore: InMemorySecureStore()),
        ),
        userProfileSyncProvider.overrideWith(
          (ref) =>
              () async => HealthSyncResult(),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: const SettingsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Finder urlField() =>
    find.ancestor(of: find.text('Base URL'), matching: find.byType(TextField));

void main() {
  testWidgets('Base URL field uses a text keyboard and accepts letters/paths', (
    tester,
  ) async {
    await pumpSettingsPage(tester);

    final field = urlField();
    await scrollTo(tester, field);

    final editable = tester.state<EditableTextState>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    // Kein Zahlen-Keyboard, wie beim früher genutzten Number-Field.
    expect(
      editable.widget.keyboardType,
      isNot(const TextInputType.numberWithOptions(decimal: true)),
    );

    await tester.enterText(field, 'https://router.example.org/api/v1/path');
    expect(find.text('https://router.example.org/api/v1/path'), findsOne);
  });

  testWidgets('Model field stays manually editable before models are loaded', (
    tester,
  ) async {
    await pumpSettingsPage(tester);

    // Ohne geladene Modell-Liste: normales Textfeld statt Drop-Down.
    final modelField = find.ancestor(
      of: find.text('Modell'),
      matching: find.byType(TextField),
    );
    await scrollTo(tester, modelField);
    expect(modelField, findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);

    await tester.enterText(modelField, 'my-custom-model');
    expect(find.text('my-custom-model'), findsOne);
  });

  testWidgets('API key field hides by default and toggles visibility', (
    tester,
  ) async {
    await pumpSettingsPage(tester);

    final apiKeyField = find.ancestor(
      of: find.text('API-Key'),
      matching: find.byType(TextField),
    );
    await scrollTo(tester, apiKeyField);

    bool obscured() => tester.widget<TextField>(apiKeyField).obscureText;

    // Default: Key ist verdeckt.
    expect(obscured(), isTrue);

    await tester.enterText(apiKeyField, 'sk-test-123');
    await tester.tap(find.byKey(const Key('toggle_api_key_visibility')));
    await tester.pumpAndSettle();

    // Nach Tippen: Key ist sichtbar und als Klartext lesbar.
    expect(obscured(), isFalse);
    expect(find.text('sk-test-123'), findsOne);

    await tester.tap(find.byKey(const Key('toggle_api_key_visibility')));
    await tester.pumpAndSettle();

    expect(obscured(), isTrue);
  });
}
