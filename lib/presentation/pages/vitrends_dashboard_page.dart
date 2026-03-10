import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/vitrends_theme.dart';
import '../widgets/smart_card.dart';
import '../../data/datasources/local_health_datasource.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/nutrition_provider.dart';

class ViTrendsDashboardPage extends ConsumerWidget {
  const ViTrendsDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heartRateAsync = ref.watch(heartRateProvider);
    final hrInsightAsync = ref.watch(heartRateInsightProvider);
    final nutritionAsync = ref.watch(nutritionProvider);
    final nutritionInsightAsync = ref.watch(nutritionAiInsightProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'ViTrends AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Einstellungen',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(heartRateProvider);
          ref.invalidate(heartRateDetailProvider);
          ref.invalidate(heartRateInsightProvider);
          ref.invalidate(nutritionProvider);
          ref.invalidate(nutritionAiInsightProvider);

          // Wait briefly to show the spinner, as providers refresh asynchronously
          await Future.delayed(const Duration(milliseconds: 500));
        },
        color: ViTrendsTheme.electricBlue,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 2x2 Dashboard Grid
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 0.85,
                children: [
                  heartRateAsync.when(
                    data: (heartRates) {
                      final latestHr = heartRates.isNotEmpty
                          ? heartRates.last.toInt().toString()
                          : '--';
                      final trendData = heartRates.isNotEmpty
                          ? heartRates
                          : const [65.0, 62.0, 60.0, 58.0, 60.0, 64.0, 66.0];

                      // Resolve insight text dynamically
                      final String insightText = hrInsightAsync.when(
                        data: (text) => text,
                        loading: () => 'Analysiere Daten...',
                        error: (e, st) => 'Analyse fehlgeschlagen.',
                      );

                      final targetHr = ref
                          .watch(settingsProvider)
                          .value
                          ?.heartRateTarget;

                      return SmartCard(
                        title: 'Ruhepuls',
                        icon: Icons.monitor_heart,
                        primaryValue: '$latestHr bpm',
                        secondaryLabel: 'Ø Letzte 7 Tage',
                        trendData: trendData,
                        accentColor: ViTrendsTheme.mintGreen,
                        aiInsightText: latestHr == '--'
                            ? 'Keine Daten'
                            : insightText,
                        targetValue: targetHr,
                        onTap: () => context.push('/cardio'),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, st) => SmartCard(
                      title: 'Ruhepuls',
                      icon: Icons.monitor_heart,
                      primaryValue: 'Fehler',
                      secondaryLabel: 'Laden fehlgeschlagen',
                      trendData: const [],
                      accentColor: Colors.redAccent,
                      aiInsightText: 'Bitte Berechtigung prüfen.',
                      onTap: () {},
                    ),
                  ),
                  SmartCard(
                    title: 'Activity',
                    icon: Icons.directions_run,
                    primaryValue: '9,543',
                    secondaryLabel: 'Schritte',
                    trendData: const [8000, 9000, 7500, 10000, 9543],
                    accentColor: ViTrendsTheme.electricBlue,
                    aiInsightText: 'Fast am heutigen Ziel!',
                    targetValue: ref
                        .watch(settingsProvider)
                        .value
                        ?.activityTarget,
                    onTap: () => context.push('/activity'),
                  ),
                  SmartCard(
                    title: 'Sleep',
                    icon: Icons.nights_stay,
                    primaryValue: '7h 20m',
                    secondaryLabel: 'Schlafdauer',
                    trendData: const [7.5, 6.8, 7.2, 8.0, 7.3],
                    accentColor: Colors.deepPurpleAccent,
                    aiInsightText: '+15% mehr Tiefschlaf heute.',
                    targetValue: ref.watch(settingsProvider).value?.sleepTarget,
                    onTap: () => context.push('/sleep'),
                  ),
                  nutritionAsync.when(
                    data: (nutritionData) {
                      final latestKcal = nutritionData.isNotEmpty
                          ? nutritionData.last.kcal.toInt().toString()
                          : '--';

                      final trendData = nutritionData.isNotEmpty
                          ? nutritionData.map((e) => e.kcal).toList()
                          : const [0.0];

                      final String insightText = nutritionInsightAsync.when(
                        data: (text) => text ?? 'Keine Daten für KI-Analyse.',
                        loading: () => 'Analysiere Ernährung...',
                        error: (e, st) => 'Analyse fehlgeschlagen.',
                      );

                      final targetNutrition = ref
                          .watch(settingsProvider)
                          .value
                          ?.nutritionTarget;

                      return SmartCard(
                        title: 'Nutrition',
                        icon: Icons.restaurant,
                        primaryValue: latestKcal,
                        secondaryLabel: 'kcal',
                        trendData: trendData,
                        accentColor: Colors.orangeAccent,
                        aiInsightText: latestKcal == '--'
                            ? 'Keine Daten'
                            : insightText,
                        targetValue: targetNutrition,
                        onTap: () => context.push('/nutrition'),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, st) => SmartCard(
                      title: 'Nutrition',
                      icon: Icons.restaurant,
                      primaryValue: 'Fehler',
                      secondaryLabel: 'kcal',
                      trendData: const [],
                      accentColor: Colors.redAccent,
                      aiInsightText: 'Bitte Berechtigung prüfen.',
                      onTap: () {},
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Large Action Buttons
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      title: 'Standard',
                      subtitle: 'Gerichte',
                      icon: Icons.bookmark_outline,
                      gradient: [
                        ViTrendsTheme.mintGreen.withValues(alpha: 0.7),
                        ViTrendsTheme.electricBlue.withValues(alpha: 0.4),
                      ],
                      onTap: () => context.push('/standard-dishes'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ActionCard(
                      title: 'Foodscanner',
                      subtitle: 'KI-Analyse',
                      imagePath: 'assets/images/food_scanner_icon.png',
                      gradient: const [
                        ViTrendsTheme.electricBlue,
                        ViTrendsTheme.mintGreen,
                      ],
                      onTap: () async {
                        final picker = ImagePicker();
                        final XFile? image = await picker.pickImage(
                          source: ImageSource.camera,
                          maxWidth: 1024,
                          maxHeight: 1024,
                          imageQuality: 85,
                        );
                        if (image != null && context.mounted) {
                          context.push('/food-scanner', extra: image.path);
                        }
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 48),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final healthDataSource = LocalHealthDataSource();
          healthDataSource.debugPrintSleepData();
        },
        backgroundColor: ViTrendsTheme.electricBlue,
        child: const Icon(Icons.nights_stay, color: Colors.black),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imagePath;
  final IconData? icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    this.imagePath,
    this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 4,
      shadowColor: gradient.first.withValues(alpha: 0.3),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -20,
                child: Opacity(
                  opacity: 0.2,
                  child: imagePath != null
                      ? Image.asset(imagePath!, width: 120, height: 120)
                      : Icon(icon, size: 120, color: Colors.black),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: imagePath != null
                          ? Image.asset(imagePath!, width: 28, height: 28)
                          : Icon(icon, size: 28, color: Colors.black87),
                    ),
                    const Spacer(),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
