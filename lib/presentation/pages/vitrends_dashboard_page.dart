import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/vitrends_theme.dart';
import '../widgets/smart_card.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/nutrition_provider.dart';
import '../../core/providers/health_permission_provider.dart';
import '../../core/providers/water_provider.dart';
import '../../core/providers/body_provider.dart';
import '../../core/providers/pending_scan_provider.dart';
import '../../core/providers/sleep_provider.dart';
import '../../core/providers/steps_provider.dart';
import '../../core/providers/data_provenance.dart';
import '../../core/services/health_settings_service.dart';

import 'package:reorderable_grid_view/reorderable_grid_view.dart';

class ViTrendsDashboardPage extends ConsumerStatefulWidget {
  const ViTrendsDashboardPage({super.key});

  @override
  ConsumerState<ViTrendsDashboardPage> createState() =>
      _ViTrendsDashboardPageState();
}

class _ViTrendsDashboardPageState extends ConsumerState<ViTrendsDashboardPage>
    with WidgetsBindingObserver {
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
    WidgetsBinding.instance.addObserver(this);
    // In a real app, we might load the saved order from SharedPreferences here
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Self-Healing: Nach einem Wechsel zurück in die App (z. B. Gewähren in
    // den Health-Connect-Einstellungen) Berechtigungen neu prüfen, damit ein
    // veraltetes "Berechtigung fehlt"-Flag verschwindet.
    if (state == AppLifecycleState.resumed) {
      ref.read(healthPermissionProvider.notifier).checkPermissions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.appTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: AppLocalizations.of(context)!.settings,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPermissionWarning(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(heartRateProvider);
                ref.invalidate(heartRateDetailProvider);
                ref.invalidate(heartRateInsightProvider);
                ref.invalidate(nutritionProvider);
                ref.invalidate(nutritionAiInsightProvider);
                ref.invalidate(waterProvider);
                ref.invalidate(sleepProvider);
                ref.invalidate(stepsProvider);
                ref.invalidate(bodyWeightProvider);
                ref.invalidate(bodyWeightDetailProvider);
                ref.invalidate(bodyWeightYearProvider);

                await Future.delayed(const Duration(milliseconds: 500));
              },
              color: ViTrendsTheme.electricBlue,
              child: ReorderableGridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.92,
                padding: const EdgeInsets.fromLTRB(8.0, 100, 8.0, 8.0),
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    final item = _cardIds.removeAt(oldIndex);
                    _cardIds.insert(newIndex, item);
                  });
                },
                children: _cardIds.map((id) => _buildCard(id)).toList(),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 8.0),
              child: Row(
                children: [
                  Expanded(child: _buildStandardDishesCard()),
                  const SizedBox(width: 12),
                  Expanded(child: _buildFoodScannerCard()),
                ],
              ),
            ),
          ),
        ],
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
      case 'standard_dishes':
        return _buildStandardDishesCard();
      case 'food_scanner':
        return _buildFoodScannerCard();
      default:
        return SizedBox(key: ValueKey(id));
    }
  }

  Widget _buildHeartRateCard() {
    final heartRateAsync = ref.watch(heartRateProvider);
    final hrInsightAsync = ref.watch(heartRateInsightProvider);

    return Container(
      key: const ValueKey('heart_rate'),
      child: heartRateAsync.when(
        data: (result) {
          final heartRates = result.data;
          final isGenerated = result.isGenerated || heartRates.isEmpty;
          final latestHr = heartRates.isNotEmpty
              ? heartRates.last.value.toInt().toString()
              : '--';
          final trendData = heartRates.isNotEmpty
              ? heartRates.map((e) => e.value).toList()
              : const [65.0, 62.0, 60.0, 58.0, 60.0, 64.0, 66.0];

          final String insightText = hrInsightAsync.when(
            data: (text) => text,
            loading: () => AppLocalizations.of(context)!.analyzingData,
            error: (e, st) => AppLocalizations.of(context)!.analysisFailed,
          );

          final targetHr = ref.watch(settingsProvider).value?.heartRateTarget;

          return SmartCard(
            title: AppLocalizations.of(context)!.heartRate,
            icon: Icons.monitor_heart,
            primaryValue: '$latestHr bpm',
            secondaryLabel: AppLocalizations.of(context)!.avg7Days,
            trendData: trendData,
            accentColor: ViTrendsTheme.mintGreen,
            aiInsightText: isGenerated
                ? AppLocalizations.of(context)!.sampleDataInsight
                : (latestHr == '--'
                      ? AppLocalizations.of(context)!.noData
                      : insightText),
            isGenerated: isGenerated,
            targetValue: targetHr,
            onTap: () => context.push('/cardio'),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => SmartCard(
          title: AppLocalizations.of(context)!.heartRate,
          icon: Icons.monitor_heart,
          primaryValue: AppLocalizations.of(context)!.error,
          secondaryLabel: AppLocalizations.of(context)!.loadFailed,
          trendData: const [],
          accentColor: Colors.redAccent,
          aiInsightText: AppLocalizations.of(context)!.checkPermission,
          onTap: () =>
              ref.read(healthPermissionProvider.notifier).requestPermissions(),
        ),
      ),
    );
  }

  Widget _buildActivityCard() {
    final settings = ref.watch(settingsProvider).value;
    final stepsAsync = ref.watch(stepsProvider);

    return Container(
      key: const ValueKey('activity'),
      child: stepsAsync.when(
        data: (steps) {
          final latest = steps.isNotEmpty ? steps.last : 0;
          final hasData = steps.any((s) => s > 0);
          final target = settings?.activityTarget;

          final permissionState = ref.watch(healthPermissionProvider);
          final String insightText;
          if (permissionState.status == HealthPermissionStatus.denied ||
              !permissionState.canReadOtherApps) {
            insightText = AppLocalizations.of(context)!
                .permissionMissingOtherApps;
          } else if (!hasData) {
            insightText = AppLocalizations.of(context)!.noData;
          } else if (target != null && latest >= target) {
            insightText = AppLocalizations.of(context)!.dailyGoalReached;
          } else {
            final remaining = target != null
                ? (target - latest).round().toString()
                : '?';
            insightText = AppLocalizations.of(context)!
                .nochSchritteBisZiel(remaining);
          }

          return SmartCard(
            title: AppLocalizations.of(context)!.activity,
            icon: Icons.directions_run,
            primaryValue: hasData ? latest.toString() : '--',
            secondaryLabel: AppLocalizations.of(context)!.stepsLabel,
            trendData: hasData
                ? steps.map((s) => s.toDouble()).toList()
                : const <double>[],
            accentColor: ViTrendsTheme.electricBlue,
            aiInsightText: insightText,
            targetValue: target,
            onTap: () {},
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => SmartCard(
          title: AppLocalizations.of(context)!.activity,
          icon: Icons.directions_run,
          primaryValue: AppLocalizations.of(context)!.error,
          secondaryLabel: AppLocalizations.of(context)!.loadFailed,
          trendData: const [],
          accentColor: Colors.redAccent,
          aiInsightText: AppLocalizations.of(context)!.checkPermission,
          onTap: () =>
              ref.read(healthPermissionProvider.notifier).requestPermissions(),
        ),
      ),
    );
  }

  Widget _buildSleepCard() {
    final settings = ref.watch(settingsProvider).value;
    final sleepAsync = ref.watch(sleepProvider);

    return Container(
      key: const ValueKey('sleep'),
      child: sleepAsync.when(
        data: (nights) {
          final latest = nights.isNotEmpty ? nights.last : null;
          final trendData = nights.length > 1
              ? nights
                    .map(
                      (n) => double.parse(n.durationHours.toStringAsFixed(2)),
                    )
                    .toList()
              : const <double>[];

          final String primaryValue;
          if (latest == null) {
            primaryValue = '--';
          } else {
            final hours = latest.duration.inHours;
            final minutes = latest.duration.inMinutes.remainder(60);
            primaryValue = '${hours}h ${minutes}m';
          }

          final permissionState = ref.watch(healthPermissionProvider);
          final String insightText;
          if (permissionState.status == HealthPermissionStatus.denied ||
              !permissionState.canReadOtherApps) {
            insightText = AppLocalizations.of(context)!
                .permissionMissingOtherApps;
          } else if (latest == null) {
            insightText = AppLocalizations.of(context)!.noData;
          } else {
            final target = settings?.sleepTarget;
            if (target == null) {
              insightText = AppLocalizations.of(context)!
                  .letzteNacht(latest.durationHours.toStringAsFixed(1));
            } else if (latest.durationHours >= target) {
              insightText = AppLocalizations.of(context)!.sleepGoalReached;
            } else {
              final remaining = (target - latest.durationHours).toStringAsFixed(
                1,
              );
              insightText = AppLocalizations.of(context)!
                  .nochBisSchlafziel(remaining);
            }
          }

          return SmartCard(
            title: AppLocalizations.of(context)!.sleep,
            icon: Icons.nights_stay,
            primaryValue: primaryValue,
            secondaryLabel: AppLocalizations.of(context)!.sleepDurationLabel,
            trendData: trendData,
            accentColor: Colors.deepPurpleAccent,
            aiInsightText: insightText,
            targetValue: settings?.sleepTarget,
            onTap: () => context.push('/sleep'),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => SmartCard(
          title: AppLocalizations.of(context)!.sleep,
          icon: Icons.nights_stay,
          primaryValue: AppLocalizations.of(context)!.error,
          secondaryLabel: AppLocalizations.of(context)!.loadFailed,
          trendData: const [],
          accentColor: Colors.redAccent,
          aiInsightText: AppLocalizations.of(context)!.checkPermission,
          onTap: () =>
              ref.read(healthPermissionProvider.notifier).requestPermissions(),
        ),
      ),
    );
  }

  Widget _buildNutritionCard() {
    final nutritionAsync = ref.watch(nutritionProvider);
    final nutritionInsightAsync = ref.watch(nutritionAiInsightProvider);

    return Container(
      key: const ValueKey('nutrition'),
      child: nutritionAsync.when(
        data: (nutritionData) {
          final latestKcal = nutritionData.isNotEmpty
              ? nutritionData.last.kcal.toInt().toString()
              : '--';

          final trendData = nutritionData.isNotEmpty
              ? nutritionData.map((e) => e.kcal).toList()
              : const <double>[];

          final permissionState = ref.watch(healthPermissionProvider);
          final historicalTargetsAsync = ref.watch(
            historicalEnergyTargetsProvider,
          );
          final targetResult = historicalTargetsAsync.value;
          final targetTrendData = targetResult?.data;
          final isTargetEstimated =
              targetResult != null &&
              targetResult.source != DataSourceKind.real;

          String insightText = nutritionInsightAsync.when(
            data: (text) =>
                text ?? AppLocalizations.of(context)!.noDataForAiInsight,
            loading: () => AppLocalizations.of(context)!.analyzingNutrition,
            error: (e, st) => AppLocalizations.of(context)!.analysisFailed,
          );

          if (permissionState.status == HealthPermissionStatus.denied ||
              !permissionState.canReadOtherApps) {
            insightText = AppLocalizations.of(context)!
                .permissionMissingOtherApps;
          }

          return SmartCard(
            title: AppLocalizations.of(context)!.nutrition,
            icon: Icons.restaurant,
            primaryValue: latestKcal,
            secondaryLabel: 'kcal',
            trendData: trendData,
            accentColor: Colors.orangeAccent,
            aiInsightText: latestKcal == '--'
                ? AppLocalizations.of(context)!.noData
                : insightText,
            targetValue: null,
            targetTrendData: targetTrendData,
            isTargetEstimated: isTargetEstimated,
            onTap: () {
              if (permissionState.status == HealthPermissionStatus.denied ||
                  !permissionState.canReadOtherApps) {
                ref
                    .read(healthPermissionProvider.notifier)
                    .requestPermissions();
              } else {
                context.push('/nutrition');
              }
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => SmartCard(
          title: AppLocalizations.of(context)!.nutrition,
          icon: Icons.restaurant,
          primaryValue: AppLocalizations.of(context)!.error,
          secondaryLabel: 'kcal',
          trendData: const [],
          accentColor: Colors.redAccent,
          aiInsightText: AppLocalizations.of(context)!.checkPermission,
          onTap: () {},
        ),
      ),
    );
  }

  Widget _buildWaterCard() {
    final waterAsync = ref.watch(waterProvider);
    final hydrationGoalAsync = ref.watch(hydrationGoalProvider);

    return Container(
      key: const ValueKey('water'),
      child: waterAsync.when(
        data: (result) {
          final trendData = result.data;
          final isGenerated = result.isGenerated;
          final isUnavailable = result.source == DataSourceKind.unavailable;
          final latest = trendData.isNotEmpty ? trendData.last : 0.0;
          final String displayValue = latest > 10
              ? '${latest.toInt()} ml'
              : '${latest.toStringAsFixed(1)} L';

          final goal = hydrationGoalAsync.value ?? 2000.0;
          final isGoalReached =
              latest >= goal || (latest < 10 && (latest * 1000) >= goal);

          // Normalize trendData to ml for the chart if it looks like liters
          final chartTrendData = trendData
              .map((v) => v < 15.0 ? v * 1000.0 : v)
              .toList();
          // Normalize goal to ml as well (it already is usually 2000+)
          final chartGoal = goal;

          return SmartCard(
            title: AppLocalizations.of(context)!.water,
            icon: Icons.water_drop,
            primaryValue: isUnavailable ? '–' : displayValue,
            secondaryLabel: AppLocalizations.of(context)!.today,
            trendData: isUnavailable ? const <double>[] : chartTrendData,
            accentColor: Colors.lightBlueAccent,
            aiInsightText: isUnavailable
                ? AppLocalizations.of(context)!.noData
                : isGenerated
                ? AppLocalizations.of(context)!.sampleDataInsight
                : (isGoalReached
                      ? AppLocalizations.of(context)!.hydrationGoalReached
                      : AppLocalizations.of(context)!.drinkWater),
            isGenerated: isGenerated,
            targetValue: chartGoal,
            onTap: () {},
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) {
          final permissionState = ref.watch(healthPermissionProvider);
          final String errMsg = (!permissionState.canReadOtherApps)
              ? AppLocalizations.of(context)!.permissionMissingOtherApps
              : AppLocalizations.of(context)!.loading;

          return SmartCard(
            title: AppLocalizations.of(context)!.water,
            icon: Icons.water_drop,
            primaryValue: AppLocalizations.of(context)!.error,
            secondaryLabel: errMsg,
            trendData: const [],
            accentColor: Colors.redAccent,
            aiInsightText: AppLocalizations.of(context)!.checkPermission,
            onTap: () => ref
                .read(healthPermissionProvider.notifier)
                .requestPermissions(),
          );
        },
      ),
    );
  }

  Widget _buildBodyCard() {
    final bodyWeightAsync = ref.watch(bodyWeightProvider);
    return Container(
      key: const ValueKey('body'),
      child: bodyWeightAsync.when(
        data: (result) {
          final trendData = result.data;
          final latest = trendData.isNotEmpty ? trendData.last : 0.0;
          return SmartCard(
            title: AppLocalizations.of(context)!.body,
            icon: Icons.scale,
            primaryValue: trendData.isEmpty
                ? '–'
                : '${latest.toStringAsFixed(1)} kg',
            secondaryLabel: AppLocalizations.of(context)!.weightLabel,
            trendData: trendData.length > 1 ? trendData : const <double>[],
            accentColor: Colors.tealAccent,
            aiInsightText: result.isGenerated
                ? AppLocalizations.of(context)!.sampleDataInsight
                : AppLocalizations.of(context)!.weightStable,
            isGenerated: result.isGenerated,
            onTap: () => context.push('/body'),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) {
          final permissionState = ref.watch(healthPermissionProvider);
          final String errMsg = (!permissionState.canReadOtherApps)
              ? AppLocalizations.of(context)!.permissionMissingOtherApps
              : AppLocalizations.of(context)!.loading;

          return SmartCard(
            title: AppLocalizations.of(context)!.body,
            icon: Icons.scale,
            primaryValue: AppLocalizations.of(context)!.error,
            secondaryLabel: errMsg,
            trendData: const [],
            accentColor: Colors.redAccent,
            aiInsightText: AppLocalizations.of(context)!.checkPermission,
            onTap: () => ref
                .read(healthPermissionProvider.notifier)
                .requestPermissions(),
          );
        },
      ),
    );
  }

  Widget _buildPermissionWarning() {
    final permissionState = ref.watch(healthPermissionProvider);
    if (permissionState.canReadOtherApps) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 100, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orangeAccent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.permissionRestricted,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  AppLocalizations.of(context)!.permissionOtherApps,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              // Direkt in die Health-Connect-Einstellungen der App wechseln;
              // nach Rückkehr Berechtigungen real nachprüfen.
              await HealthSettingsService.openHealthConnectSettings();
              if (!mounted) return;
              await ref
                  .read(healthPermissionProvider.notifier)
                  .requestPermissions();
            },
            child: Text(
              AppLocalizations.of(context)!.settings,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandardDishesCard() {
    return _ActionCard(
      key: const ValueKey('favorites'),
      title: AppLocalizations.of(context)!.favorites,
      subtitle: AppLocalizations.of(context)!.favoritesSub,
      icon: Icons.bookmark_outline,
      gradient: [
        ViTrendsTheme.mintGreen.withValues(alpha: 0.7),
        ViTrendsTheme.electricBlue.withValues(alpha: 0.4),
      ],
      onTap: () => context.push('/favorites'),
    );
  }

  Widget _buildFoodScannerCard() {
    return _ActionCard(
      key: const ValueKey('food_scanner'),
      title: AppLocalizations.of(context)!.foodScanner,
      subtitle: AppLocalizations.of(context)!.foodScannerSub,
      imagePath: 'assets/images/food_scanner_icon.png',
      gradient: const [ViTrendsTheme.electricBlue, ViTrendsTheme.mintGreen],
      onTap: () async {
        // Await the future to ensure we have the latest state from the database,
        // especially on app start where the provider might still be loading.
        final pendingScans = await ref.read(pendingScansProvider.future);
        if (pendingScans.isNotEmpty) {
          if (!mounted) return;
          showDialog(
            context: context,
            builder: (dialogCtx) => AlertDialog(
              title: Text(AppLocalizations.of(context)!.pendingScansTitle),
              content: Text(
                AppLocalizations.of(context)!
                    .pendingScansContent(pendingScans.length),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    Navigator.pop(dialogCtx);
                    final picker = ImagePicker();
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.camera,
                      maxWidth: 1024,
                      maxHeight: 1024,
                      imageQuality: 85,
                    );
                    if (image != null && mounted) {
                      context.push('/food-scanner', extra: image.path);
                    }
                  },
                  child: Text(AppLocalizations.of(context)!.newScan),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogCtx);
                    context.push(
                      '/food-scanner',
                      extra: {
                        'imagePath': pendingScans.first.imagePath,
                        'pendingScanId': pendingScans.first.id,
                        'createdAt': pendingScans.first.createdAt,
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ViTrendsTheme.electricBlue,
                    foregroundColor: Colors.black,
                  ),
                  child: Text(AppLocalizations.of(context)!.processPending),
                ),
              ],
            ),
          );
          return;
        }

        final picker = ImagePicker();
        final XFile? image = await picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        if (image != null) {
          if (mounted) {
            context.push('/food-scanner', extra: image.path);
          }
        }
      },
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
    super.key,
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      shadowColor: gradient.first.withValues(alpha: 0.2),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 80, // Reduced height for bottom fixed position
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
                right: 8,
                bottom: 4,
                child: Opacity(
                  opacity: 0.12, // Slightly more subtle
                  child: imagePath != null
                      ? Image.asset(imagePath!, width: 64, height: 64)
                      : Icon(icon, size: 64, color: Colors.black),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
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
