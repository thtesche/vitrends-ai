import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/vitrends_theme.dart';
import '../widgets/smart_card.dart';
import '../../data/datasources/local_health_datasource.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../core/providers/settings_provider.dart';

class ViTrendsDashboardPage extends ConsumerWidget {
  const ViTrendsDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heartRateAsync = ref.watch(heartRateProvider);
    final hrInsightAsync = ref.watch(heartRateInsightProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Einstellungen',
            color:
                Theme.of(context).appBarTheme.iconTheme?.color ??
                Colors.black87,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(heartRateProvider);
          ref.invalidate(heartRateDetailProvider);
          ref.invalidate(heartRateInsightProvider);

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
                  SmartCard(
                    title: 'Nutrition',
                    icon: Icons.restaurant,
                    primaryValue: '1,850',
                    secondaryLabel: 'kcal',
                    trendData: const [2000, 1900, 2100, 1850],
                    accentColor: Colors.orangeAccent,
                    aiInsightText: 'Gute Proteinabdeckung.',
                    targetValue: ref
                        .watch(settingsProvider)
                        .value
                        ?.nutritionTarget,
                    onTap: () => context.push('/nutrition'),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Section heading
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: ViTrendsTheme.electricBlue,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'KI Food Scanner',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: ViTrendsTheme.electricBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // AI Food Scanner Card
              Card(
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: InkWell(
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
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          ViTrendsTheme.electricBlue.withValues(alpha: 0.8),
                          ViTrendsTheme.mintGreen.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Was isst du gerade?',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Scanne dein Essen für kcal & mehr',
                                style: TextStyle(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.black,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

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
