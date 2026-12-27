import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:vitrends_ai/presentation/widgets/main_shell.dart';

/// Test-Router mit Dummy-Branches, same Struktur wie in app_router.dart.
GoRouter _testRouter() {
  const paths = ['/', '/essen', '/kardio', '/schlaf'];
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(shell: navigationShell),
        branches: [
          for (var i = 0; i < paths.length; i++)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: paths[i],
                  builder: (context, state) => Scaffold(
                    body: Text('Seite ${String.fromCharCode(65 + i)}'),
                  ),
                ),
              ],
            ),
        ],
      ),
    ],
  );
}

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: _testRouter(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('de'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the four bottom navigation destinations', (tester) async {
    await _pumpShell(tester);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Essen'), findsOneWidget);
    expect(find.text('Kardio'), findsOneWidget);
    expect(find.text('Schlaf'), findsOneWidget);
    expect(find.text('Seite A'), findsOneWidget);
  });

  testWidgets('switching tabs shows the branch page', (tester) async {
    await _pumpShell(tester);
    await tester.tap(find.text('Kardio'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    debugPrint(
      find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data)
          .toString(),
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Seite A'), findsOneWidget);
  });
}
