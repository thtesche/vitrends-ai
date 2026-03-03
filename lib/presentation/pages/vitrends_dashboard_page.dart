import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/ai_insights_provider.dart';
import '../../core/theme/vitrends_theme.dart';
import '../widgets/smart_card.dart';
import '../../data/datasources/local_health_datasource.dart';

class ViTrendsDashboardPage extends ConsumerWidget {
  const ViTrendsDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(aiInsightsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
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
        onRefresh: () => ref.read(aiInsightsProvider.notifier).fetchInsights(),
        color: ViTrendsTheme.electricBlue,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with Logo and Text Overlap
              const SizedBox(height: 60), // Push down below appbar
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // Logo Container
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: ViTrendsTheme.electricBlue.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/logo.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: ViTrendsTheme.electricBlue.withValues(alpha: 0.2),
                                  child: const Icon(
                                    Icons.psychology, 
                                    size: 50,
                                    color: Colors.white,
                                  ),
                                );
                              },
                            ),
                            // Optional dark overlay if needed
                            Container(
                              color: Colors.black.withValues(alpha: 0.3),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Fancy Text overlapping the logo
                    Positioned(
                      bottom: -15, // Extend beyond the bottom of the logo
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [
                            ViTrendsTheme.mintGreen,
                            Colors.white,
                            ViTrendsTheme.electricBlue,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        child: const Text(
                          'ViTrends AI',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            color: Colors.white, // Required for ShaderMask
                            shadows: [
                              Shadow(
                                color: Colors.black87,
                                offset: Offset(0, 4),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48), // Add space after the overlapping text

              const SizedBox(height: 28),

              // 2x2 Dashboard Grid
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 0.85,
                children: [
                  SmartCard(
                    title: 'Cardiovascular',
                    icon: Icons.monitor_heart,
                    primaryValue: '64 bpm',
                    secondaryLabel: 'Ruhepuls',
                    trendData: const [65, 62, 60, 58, 60, 64, 66],
                    accentColor: ViTrendsTheme.mintGreen,
                    aiInsightText: 'Dein Ruhepuls ist im optimalen Bereich.',
                    onTap: () => context.push('/cardio'),
                  ),
                  SmartCard(
                    title: 'Activity',
                    icon: Icons.directions_run,
                    primaryValue: '9,543',
                    secondaryLabel: 'Schritte',
                    trendData: const [8000, 9000, 7500, 10000, 9543],
                    accentColor: ViTrendsTheme.electricBlue,
                    aiInsightText: 'Fast am heutigen Ziel!',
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
          healthDataSource.debugPrintHeartRate();
        },
        backgroundColor: ViTrendsTheme.electricBlue,
        child: const Icon(Icons.monitor_heart, color: Colors.black),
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
