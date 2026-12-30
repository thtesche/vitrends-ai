import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/vitrends_theme.dart';
import 'core/router/app_router.dart';
import 'core/services/app_log_service.dart';

import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Datums-Formatierung explizit in App-Sprachen (unabhaengig vom
  // Geraete-Locale), z. B. fuer Tages-Header in der Mahlzeiten-Liste.
  await initializeDateFormatting();
  AppLogService.instance.registerGlobalErrorHandlers();
  AppLogService.instance.info('App', 'App gestartet');
  runApp(const ProviderScope(child: ViTrendsApp()));
}

class ViTrendsApp extends ConsumerWidget {
  const ViTrendsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'ViTrends AI',
      debugShowCheckedModeBanner: false,
      theme: ViTrendsTheme.lightTheme,
      darkTheme: ViTrendsTheme.darkTheme,
      themeMode: ThemeMode.dark,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('de'), Locale('en')],
      routerConfig: appRouter,
    );
  }
}
