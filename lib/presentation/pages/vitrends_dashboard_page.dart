import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/ai_insights_provider.dart';
import '../../core/theme/vitrends_theme.dart';
import '../widgets/smart_card.dart';
import '../../data/datasources/local_health_datasource.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../core/providers/settings_provider.dart';

class ViTrendsDashboardPage extends ConsumerWidget {
  const ViTrendsDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(aiInsightsProvider);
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
            color: Colors.white,
            onPressed: () => context.push('/settings'),
          ),
          if (insightsAsync.hasValue && insightsAsync.value != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Insights neu laden',
              onPressed: () =>
                  ref.read(aiInsightsProvider.notifier).fetchInsights(),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(heartRateProvider);
          ref.invalidate(heartRateDetailProvider);
          ref.invalidate(heartRateInsightProvider);
          ref.read(aiInsightsProvider.notifier).fetchInsights();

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
                    'Gemini Insights',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: ViTrendsTheme.electricBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // AI content area
              insightsAsync.when(
                loading: _buildLoading,
                error: (e, _) => _buildError(e, ref),
                data: (briefing) => briefing == null
                    ? _buildPromptCard(ref)
                    : _buildInsightsColumn(briefing, ref),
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

  // ─────────────────────────────────────────
  // Widgets
  // ─────────────────────────────────────────

  Widget _buildLoading() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Column(
          children: [
            const CircularProgressIndicator(color: ViTrendsTheme.electricBlue),
            const SizedBox(height: 16),
            Text(
              'Gemini analysiert deine Gesundheits­daten …',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(Object error, WidgetRef ref) {
    return Card(
      color: Colors.red.shade900.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.redAccent,
              size: 36,
            ),
            const SizedBox(height: 12),
            Text(
              'Fehler beim Laden der Insights:\n$error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.read(aiInsightsProvider.notifier).fetchInsights(),
              icon: const Icon(Icons.refresh),
              label: const Text('Erneut versuchen'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ViTrendsTheme.electricBlue,
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptCard(WidgetRef ref) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => ref.read(aiInsightsProvider.notifier).fetchInsights(),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [ViTrendsTheme.electricBlue, ViTrendsTheme.mintGreen],
                ).createShader(bounds),
                child: const Icon(
                  Icons.psychology,
                  size: 56,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'AI Insights anfordern',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Tippe hier, um Gemini deine Gesundheits­daten analysieren zu lassen.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      ViTrendsTheme.electricBlue,
                      ViTrendsTheme.mintGreen,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.black, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Analysieren',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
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

  Widget _buildInsightsColumn(AiHealthBriefing briefing, WidgetRef ref) {
    final colors = [
      ViTrendsTheme.electricBlue,
      ViTrendsTheme.mintGreen,
      const Color(0xFFFF6B9D),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Summary banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ViTrendsTheme.electricBlue.withValues(alpha: 0.15),
                ViTrendsTheme.mintGreen.withValues(alpha: 0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ViTrendsTheme.electricBlue.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🤖 ', style: TextStyle(fontSize: 20)),
              Expanded(
                child: Text(
                  briefing.summary,
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Individual insight cards
        ...briefing.insights.asMap().entries.map((entry) {
          final i = entry.key;
          final insight = entry.value;
          final color = colors[i % colors.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _AiInsightCard(insight: insight, accentColor: color),
          );
        }),
      ],
    );
  }
}

// ─────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────

class _AiInsightCard extends StatelessWidget {
  final AiInsight insight;
  final Color accentColor;

  const _AiInsightCard({required this.insight, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  insight.emoji,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insight.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    insight.content,
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
