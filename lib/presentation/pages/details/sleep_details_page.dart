import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:vitrends_ai/core/providers/hrv_provider.dart';
import 'package:vitrends_ai/presentation/widgets/sleep_hrv_chart.dart';

class SleepDetailsPage extends ConsumerWidget {
  const SleepDetailsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hrvAsync = ref.watch(hrvProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.sleepDetails),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── HRV Chart Card ──────────────────────────────────────
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.favorite_border,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context)!.hrvTitle30Days,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context)!.hrvDescription,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: hrvAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(
                        child: Text(
                          AppLocalizations.of(context)!
                              .loadErrorWithMessage(e.toString()),
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      data: (data) => SleepHrvChart(data: data),
                    ),
                  ),
                  // Summary stats below chart
                  if (hrvAsync.value != null && hrvAsync.value!.isNotEmpty)
                    _HrvSummary(data: hrvAsync.value!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HrvSummary extends StatelessWidget {
  final List<HrvDataPoint> data;

  const _HrvSummary({required this.data});

  @override
  Widget build(BuildContext context) {
    final latest = data.last.rmssd;
    final avg = data.map((e) => e.rmssd).reduce((a, b) => a + b) / data.length;
    final max = data.map((e) => e.rmssd).reduce((a, b) => a > b ? a : b);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatTile(
            label: AppLocalizations.of(context)!.currently,
            value: '${latest.toStringAsFixed(1)} ms',
          ),
          _StatTile(
            label: AppLocalizations.of(context)!.avg30Days,
            value: '${avg.toStringAsFixed(1)} ms',
          ),
          _StatTile(
            label: AppLocalizations.of(context)!.maximum,
            value: '${max.toStringAsFixed(1)} ms',
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
