import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/vitrends_theme.dart';
import 'presentation/pages/vitrends_dashboard_page.dart';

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

class ViTrendsApp extends StatelessWidget {
  const ViTrendsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ViTrends AI',
      debugShowCheckedModeBanner: false,
      theme: ViTrendsTheme.darkTheme,
      home: const ViTrendsDashboardPage(),
    );
  }
}
