import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/vitrends_theme.dart';
import 'presentation/pages/vitrends_dashboard_page.dart';
import 'presentation/pages/login_page.dart';
import 'core/providers/auth_provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    const ProviderScope(
      child: ViTrendsApp(),
    ),
  );
}

class ViTrendsApp extends ConsumerWidget {
  const ViTrendsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'ViTrends AI',
      debugShowCheckedModeBanner: false,
      theme: ViTrendsTheme.darkTheme,
      home: authState.when(
        data: (user) {
          if (user != null) {
            return const ViTrendsDashboardPage();
          }
          return const LoginPage();
        },
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => Scaffold(
          body: Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
