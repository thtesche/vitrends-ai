import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/vitrends_theme.dart';
import '../widgets/smart_card.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/nutrition_provider.dart';
import '../../core/providers/water_provider.dart';
import '../../core/providers/body_provider.dart';

class ViTrendsDashboardPage extends ConsumerStatefulWidget {
  const ViTrendsDashboardPage({super.key});

  @override
  ConsumerState<ViTrendsDashboardPage> createState() =>
      _ViTrendsDashboardPageState();
}

class _ViTrendsDashboardPageState extends ConsumerState<ViTrendsDashboardPage> {
  final List<String> _cardIds = [
    'heart_rate',
    'activity',
    'sleep',
    'nutrition',
    'water',
    'body',
  ];

  @override
  void initState() {
    super.initState();
    // In a real app, we might load the saved order from SharedPreferences here
  }

  @override
  Widget build(BuildContext context) {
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
          ref.invalidate(waterProvider);
          ref.invalidate(bodyWeightProvider);

          await Future.delayed(const Duration(milliseconds: 500));
        },
        color: ViTrendsTheme.electricBlue,
        child: ReorderableListView(
          padding: const EdgeInsets.fromLTRB(16.0, 100, 16.0, 32.0),
          onReorder: (oldIndex, newIndex) {
            setState(() {
              if (newIndex > oldIndex) newIndex -= 1;
              final item = _cardIds.removeAt(oldIndex);
              _cardIds.insert(newIndex, item);
            });
          },
          children: [
            ..._cardIds.map((id) => _buildCard(id)),

            // Action Buttons (Not reorderable for now, or put them in the list if desired)
            // For now, let's keep them at the bottom of the list but make them reorderable items too?
            // Actually, the user said "Alle Kacheln", so let's make them part of the list.
            _buildActionCards(key: const ValueKey('action_cards')),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String id) {
    switch (id) {
      case 'heart_rate':
        return _buildHeartRateCard();
      case 'activity':
        return _buildActivityCard();
      case 'sleep':
        return _buildSleepCard();
      case 'nutrition':
        return _buildNutritionCard();
      case 'water':
        return _buildWaterCard();
      case 'body':
        return _buildBodyCard();
      default:
        return SizedBox(key: ValueKey(id));
    }
  }

  Widget _buildHeartRateCard() {
    final heartRateAsync = ref.watch(heartRateProvider);
    final hrInsightAsync = ref.watch(heartRateInsightProvider);

    return SizedBox(
      key: const ValueKey('heart_rate'),
      height: 180,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: heartRateAsync.when(
          data: (heartRates) {
            final latestHr = heartRates.isNotEmpty
                ? heartRates.last.value.toInt().toString()
                : '--';
            final trendData = heartRates.isNotEmpty
                ? heartRates.map((e) => e.value).toList()
                : const [65.0, 62.0, 60.0, 58.0, 60.0, 64.0, 66.0];

            final String insightText = hrInsightAsync.when(
              data: (text) => text,
              loading: () => 'Analysiere Daten...',
              error: (e, st) => 'Analyse fehlgeschlagen.',
            );

            final targetHr = ref.watch(settingsProvider).value?.heartRateTarget;

            return SmartCard(
              title: 'Ruhepuls',
              icon: Icons.monitor_heart,
              primaryValue: '$latestHr bpm',
              secondaryLabel: 'Ø Letzte 7 Tage',
              trendData: trendData,
              accentColor: ViTrendsTheme.mintGreen,
              aiInsightText: latestHr == '--' ? 'Keine Daten' : insightText,
              targetValue: targetHr,
              onTap: () => context.push('/cardio'),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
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
      ),
    );
  }

  Widget _buildActivityCard() {
    final settings = ref.watch(settingsProvider).value;
    return SizedBox(
      key: const ValueKey('activity'),
      height: 180,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: SmartCard(
          title: 'Activity',
          icon: Icons.directions_run,
          primaryValue: '9,543',
          secondaryLabel: 'Schritte',
          trendData: const [8000, 9000, 7500, 10000, 9543],
          accentColor: ViTrendsTheme.electricBlue,
          aiInsightText: 'Fast am heutigen Ziel!',
          targetValue: settings?.activityTarget,
          onTap: () => context.push('/activity'),
        ),
      ),
    );
  }

  Widget _buildSleepCard() {
    final settings = ref.watch(settingsProvider).value;
    return SizedBox(
      key: const ValueKey('sleep'),
      height: 180,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: SmartCard(
          title: 'Sleep',
          icon: Icons.nights_stay,
          primaryValue: '7h 20m',
          secondaryLabel: 'Schlafdauer',
          trendData: const [7.5, 6.8, 7.2, 8.0, 7.3],
          accentColor: Colors.deepPurpleAccent,
          aiInsightText: '+15% mehr Tiefschlaf heute.',
          targetValue: settings?.sleepTarget,
          onTap: () => context.push('/sleep'),
        ),
      ),
    );
  }

  Widget _buildNutritionCard() {
    final nutritionAsync = ref.watch(nutritionProvider);
    final nutritionInsightAsync = ref.watch(nutritionAiInsightProvider);

    return SizedBox(
      key: const ValueKey('nutrition'),
      height: 180,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: nutritionAsync.when(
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
              aiInsightText: latestKcal == '--' ? 'Keine Daten' : insightText,
              targetValue: targetNutrition,
              onTap: () => context.push('/nutrition'),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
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
      ),
    );
  }

  Widget _buildWaterCard() {
    final waterAsync = ref.watch(waterProvider);
    return SizedBox(
      key: const ValueKey('water'),
      height: 180,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: waterAsync.when(
          data: (trendData) {
            final latest = trendData.isNotEmpty ? trendData.last : 0.0;
            final String displayValue = latest > 10
                ? '${latest.toInt()} ml'
                : '${latest.toStringAsFixed(1)} L';

            return SmartCard(
              title: 'Wasser',
              icon: Icons.water_drop,
              primaryValue: displayValue,
              secondaryLabel: 'Heute',
              trendData: trendData,
              accentColor: Colors.lightBlueAccent,
              aiInsightText: latest >= 2000 || latest >= 2.0
                  ? 'Ziel erreicht! Gut hydriert.'
                  : 'Trink noch ein Glas Wasser.',
              onTap: () {},
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => SmartCard(
            title: 'Wasser',
            icon: Icons.water_drop,
            primaryValue: 'Fehler',
            secondaryLabel: 'Laden fehlgeschlagen',
            trendData: const [],
            accentColor: Colors.redAccent,
            aiInsightText: 'Bitte Berechtigung prüfen.',
            onTap: () {},
          ),
        ),
      ),
    );
  }

  Widget _buildBodyCard() {
    final bodyWeightAsync = ref.watch(bodyWeightProvider);
    return SizedBox(
      key: const ValueKey('body'),
      height: 180,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: bodyWeightAsync.when(
          data: (trendData) {
            final latest = trendData.isNotEmpty ? trendData.last : 0.0;
            return SmartCard(
              title: 'Körper',
              icon: Icons.scale,
              primaryValue: '${latest.toStringAsFixed(1)} kg',
              secondaryLabel: 'Gewicht',
              trendData: trendData.length > 1 ? trendData : const [0.0],
              accentColor: Colors.tealAccent,
              aiInsightText: 'Dein Gewicht ist stabil.',
              onTap: () {},
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => SmartCard(
            title: 'Körper',
            icon: Icons.scale,
            primaryValue: 'Fehler',
            secondaryLabel: 'Laden fehlgeschlagen',
            trendData: const [],
            accentColor: Colors.redAccent,
            aiInsightText: 'Bitte Berechtigung prüfen.',
            onTap: () {},
          ),
        ),
      ),
    );
  }

  Widget _buildActionCards({required Key key}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.only(top: 16, bottom: 32),
      child: Row(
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
                if (image != null) {
                  if (!mounted) return;
                  context.push('/food-scanner', extra: image.path);
                }
              },
            ),
          ),
        ],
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
