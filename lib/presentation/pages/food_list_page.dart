import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/meal_log_provider.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../domain/entities/eaten_meal.dart';
import '../../l10n/app_localizations.dart';
import '../utils/meal_grouping.dart';

/// Liste der per Health Connect gespeicherten Mahlzeiten ("gegessene
/// Sachen"), gruppiert nach Tag (Heute/Gestern/Datum) mit den Segmenten
/// Vormittag/Mittag/Abend.
///
/// Loeschen ist unterstuetzt (Health Connect erlaubt nur das Loeschen
/// eigener Records); Bearbeiten ist nicht moeglich, weil weder Health
/// Connect noch das health-Paket Records updaten unterstuetzen.
class FoodListPage extends ConsumerWidget {
  const FoodListPage({super.key});

  static String _dayLabel(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final yesterday = todayDate.subtract(const Duration(days: 1));
    if (date == todayDate) return l10n.today;
    if (date == yesterday) return l10n.yesterday;
    return formatDayLabel(date, Localizations.localeOf(context).languageCode);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealsAsync = ref.watch(mealLogProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.foodListTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: mealsAsync.when(
        data: (meals) {
          if (meals.isEmpty) {
            return Center(child: Text(l10n.mealLogEmpty));
          }

          final groups = groupMealsByDay(meals);

          return SafeArea(
            top: false,
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(mealLogProvider);
              },
              child: CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  for (final group in groups) ...[
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _DayHeaderDelegate(
                        label: _dayLabel(context, group.date),
                      ),
                    ),
                    for (final segment in group.segments) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: Text(
                            _segmentLabel(l10n, segment),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return _MealTile(
                            meal: group.bySegment[segment]![index],
                          );
                        }, childCount: group.bySegment[segment]!.length),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 4)),
                    ],
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 28)),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text(l10n.errorWithMessage(e.toString()))),
      ),
    );
  }

  static String _segmentLabel(AppLocalizations l10n, MealSegment segment) {
    switch (segment) {
      case MealSegment.morning:
        return l10n.morningSegment;
      case MealSegment.midday:
        return l10n.middaySegment;
      case MealSegment.evening:
        return l10n.eveningSegment;
    }
  }
}

class _DayHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String label;

  const _DayHeaderDelegate({required this.label});

  @override
  double get minExtent => 44;
  @override
  double get maxExtent => 44;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            label,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_DayHeaderDelegate old) => old.label != label;
}

class _MealTile extends ConsumerWidget {
  final EatenMeal meal;

  const _MealTile({required this.meal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        key: ValueKey(meal.uuid),
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: const Icon(Icons.restaurant),
          title: Text(
            meal.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // Die generierte Signatur ist positionell:
                // mealMacroLine(carbs, fat, kcal, protein).
                l10n.mealMacroLine(
                  meal.carbs.toStringAsFixed(1),
                  meal.fat.toStringAsFixed(1),
                  meal.kcal <= 0 ? '-' : meal.kcal.toInt().toString(),
                  meal.protein.toStringAsFixed(1),
                ),
              ),
              Text(
                formatMealTime(
                  meal.timestamp,
                  Localizations.localeOf(context).languageCode,
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).textTheme.bodySmall?.color
                      ?.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: l10n.delete,
            onPressed: () => _confirmDelete(context, ref, meal),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    EatenMeal meal,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteMealConfirm(meal.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final healthData = ref.read(healthDataSourceProvider);
      await healthData.deleteHealthRecord(meal);
      ref.invalidate(mealLogProvider);
      if (context.mounted) {
        final messenger = ScaffoldMessenger.of(context);
        final snackL10n = AppLocalizations.of(context)!;
        messenger.showSnackBar(
          SnackBar(
            content: Text(snackL10n.mealDeleted(meal.name)),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
            // material_ui laesst SnackBars standardmaessig bestehen.
            persist: false,
          ),
        );
      }
    }
  }
}
