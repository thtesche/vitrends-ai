import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/vitrends_theme.dart';
import 'presentation/pages/vitrends_dashboard_page.dart';

void main() {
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
