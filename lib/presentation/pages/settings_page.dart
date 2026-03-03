import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/vitrends_theme.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _heartRateController = TextEditingController();
  final _activityController = TextEditingController();
  final _sleepController = TextEditingController();
  final _nutritionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize text fields after the first frame based on current provider state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settingsAsync = ref.read(settingsProvider);
      if (settingsAsync.value != null) {
        _heartRateController.text = settingsAsync.value!.heartRateTarget
            .toString();
        _activityController.text = settingsAsync.value!.activityTarget
            .toString();
        _sleepController.text = settingsAsync.value!.sleepTarget.toString();
        _nutritionController.text = settingsAsync.value!.nutritionTarget
            .toString();
      }
    });
  }

  @override
  void dispose() {
    _heartRateController.dispose();
    _activityController.dispose();
    _sleepController.dispose();
    _nutritionController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final heartRate = double.tryParse(_heartRateController.text);
    final activity = double.tryParse(_activityController.text);
    final sleep = double.tryParse(_sleepController.text);
    final nutrition = double.tryParse(_nutritionController.text);

    ref
        .read(settingsProvider.notifier)
        .updateSettings(
          heartRate: heartRate,
          activity: activity,
          sleep: sleep,
          nutrition: nutrition,
        );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Zielwerte gespeichert.')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: ViTrendsTheme.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Zielwerte Einstellungen',
          style: TextStyle(color: Colors.white),
        ),
        leading: BackButton(
          color: Colors.white,
          onPressed: () => context.pop(),
        ),
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Fehler beim Laden: $e')),
        data: (settings) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                _buildTargetField(
                  title: 'Ziel Ruhepuls (bpm)',
                  controller: _heartRateController,
                  icon: Icons.monitor_heart,
                  color: ViTrendsTheme.mintGreen,
                ),
                const SizedBox(height: 16),
                _buildTargetField(
                  title: 'Ziel Schritte (Tag)',
                  controller: _activityController,
                  icon: Icons.directions_run,
                  color: ViTrendsTheme.electricBlue,
                ),
                const SizedBox(height: 16),
                _buildTargetField(
                  title: 'Ziel Schlaf (Stunden)',
                  controller: _sleepController,
                  icon: Icons.nights_stay,
                  color: Colors.deepPurpleAccent,
                ),
                const SizedBox(height: 16),
                _buildTargetField(
                  title: 'Ziel Kalorien (kcal)',
                  controller: _nutritionController,
                  icon: Icons.restaurant,
                  color: Colors.orangeAccent,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ViTrendsTheme.electricBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Speichern',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTargetField({
    required String title,
    required TextEditingController controller,
    required IconData icon,
    required Color color,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: title,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
        prefixIcon: Icon(icon, color: color),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: color),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
