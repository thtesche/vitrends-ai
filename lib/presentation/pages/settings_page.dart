import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/settings_provider.dart';

import 'package:vitrends_ai/l10n/app_localizations.dart';

import '../../core/providers/user_profile_provider.dart';
import '../../core/theme/vitrends_theme.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/samsung_health_import_service.dart';
import '../../core/services/openai_chat_service.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _heartRateController = TextEditingController();
  final _activityController = TextEditingController();
  final _sleepController = TextEditingController();
  final _openaiUrlController = TextEditingController();
  final _openaiModelController = TextEditingController();
  final _openaiKeyController = TextEditingController();

  ActivityLevel _activityLevel = ActivityLevel.moderatelyActive;

  // User Profile Controllers
  final _birthYearController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  DietaryPreference _dietaryPreference = DietaryPreference.omnivore;

  bool _isSyncing = false;
  bool _isApiKeyObscured = true;
  String? _samsungHealthPath;

  // Model dropdown state (filled via GET {base_url}/models)
  List<String> _availableModels = const [];
  String? _selectedModel;
  bool _isLoadingModels = false;
  String? _modelsError;

  @override
  void initState() {
    super.initState();
    _loadSamsungHealthPath();
    // Initialize text fields after the first frame based on current provider state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settingsAsync = ref.read(settingsProvider);
      if (settingsAsync.value != null) {
        _heartRateController.text = settingsAsync.value!.heartRateTarget
            .toString();
        _activityController.text = settingsAsync.value!.activityTarget
            .toString();
        _sleepController.text = settingsAsync.value!.sleepTarget.toString();
        _activityLevel = settingsAsync.value!.activityLevel;

        _birthYearController.text = settingsAsync.value!.birthYear.toString();
        _heightController.text = settingsAsync.value!.height.toStringAsFixed(2);
        _weightController.text = settingsAsync.value!.weight.toString();
        _dietaryPreference = settingsAsync.value!.dietaryPreference;
        _openaiUrlController.text = settingsAsync.value!.openaiBaseUrl ?? '';
        _openaiModelController.text = settingsAsync.value!.openaiModel ?? '';
        _selectedModel = settingsAsync.value!.openaiModel;
        _openaiKeyController.text = settingsAsync.value!.openaiApiKey ?? '';

        // Automatically sync from health when entering the page
        _syncFromHealth(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _heartRateController.dispose();
    _activityController.dispose();
    _sleepController.dispose();
    _birthYearController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _openaiUrlController.dispose();
    _openaiModelController.dispose();
    _openaiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadSamsungHealthPath() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _samsungHealthPath = prefs.getString('samsung_health_import_path');
    });
  }

  Future<void> _runSamsungHealthImport() async {
    setState(() {
      _isSyncing = true;
    });

    try {
      // Reading the export from /storage/emulated/0/Download requires
      // "All files access" on Android 11+. Without it the export
      // directory appears empty, so ask first and bail out early.
      if (!await SamsungHealthImportService.hasAllFilesAccess()) {
        if (mounted) {
          await showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Dateizugriff erforderlich'),
              content: const Text(
                'Zum Lesen des Samsung-Health-Exports braucht die App '
                'den Zugriff auf alle Dateien. Bitte aktiviere in den '
                'geöffneten Einstellungen „Zugriff auf alle Dateien“ '
                'für ViTrends und starte dann den Import erneut.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
          await SamsungHealthImportService.requestAllFilesAccess();
        }
        return;
      }

      final importService = ref.read(samsungHealthImportServiceProvider);
      // Sleep first: the HRV import aggregates per sleep session found
      // in Health Connect.
      final sleepResult = await importService.importSleepData(
        _samsungHealthPath,
      );
      final bpResult = await importService.importBloodPressureData(
        _samsungHealthPath,
      );
      final hrvResult = await importService.importHrvData(_samsungHealthPath);
      if (mounted) {
        final errors = [
          if (sleepResult.hasError) 'Schlaf: ${sleepResult.error}',
          if (bpResult.hasError) 'Blutdruck: ${bpResult.error}',
          if (hrvResult.hasError) 'HRV: ${hrvResult.error}',
        ];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            content: Text(
              errors.isEmpty
                  ? 'Import fertig: ${sleepResult.imported} Schlaf-Sessions, '
                        '${bpResult.imported} Blutdruck, ${hrvResult.imported} HRV.'
                  : 'Import mit Fehlern: ${errors.join(' · ')}',
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            content: Text(
              'Fehler beim Import: $e',
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  Future<void> _runSamsungHealthHealthImportDefault() async {
    await _runSamsungHealthImport();
  }

  Future<void> _testOpenAiConnection() async {
    final baseUrl = _openaiUrlController.text.trim();
    final apiKey = _openaiKeyController.text.trim();

    if (baseUrl.isEmpty || apiKey.isEmpty) {
      setState(() {
        _modelsError = 'Bitte Base-URL und API-Key eingeben, bevor die Modelle geladen werden.';
      });
      return;
    }

    setState(() {
      _isLoadingModels = true;
      _modelsError = null;
    });

    final service = OpenAiChatService(
      baseUrl: baseUrl,
      model: _openaiModelController.text.trim(),
      apiKey: apiKey,
    );

    try {
      final models = await service.fetchModels();
      if (!mounted) return;
      setState(() {
        _availableModels = models;
        // Behalte die aktuelle Auswahl, falls sie weiter existiert.
        if (_selectedModel != null && !models.contains(_selectedModel)) {
          _selectedModel = null;
        }
        if (_selectedModel != null) {
          _openaiModelController.text = _selectedModel!;
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            content: Text(
              'Verbindung OK! ${models.length} Modelle gefunden.',
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _modelsError = 'Modelle konnten nicht geladen werden: $e';
        });
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Verbindungstest Fehler'),
            content: Text(e.toString()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      service.dispose();
      if (mounted) {
        setState(() {
          _isLoadingModels = false;
        });
      }
    }
  }

  Future<void> _syncFromHealth({bool silent = false}) async {
    setState(() {
      _isSyncing = true;
    });

    if (!silent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          content: Text(
            'Abgleich mit Health Connect läuft...',
            style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
          ),
        ),
      );
    }

    final syncFn = ref.read(userProfileSyncProvider);
    final result = await syncFn();

    if (result.height != null) {
      _heightController.text = result.height!.toStringAsFixed(2);
    }
    if (result.weight != null) {
      _weightController.text = result.weight!.toStringAsFixed(1);
    }

    setState(() {
      _isSyncing = false;
    });

    if (!silent) {
      if (!mounted) return;
      if (result.height != null || result.weight != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            content: Text(
              'Daten erfolgreich synchronisiert.',
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            content: Text(
              'Keine aktuellen Daten gefunden.',
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        );
      }
    }
  }

  void _saveSettings() {
    final heartRate = double.tryParse(_heartRateController.text);
    final activity = double.tryParse(_activityController.text);
    final sleep = double.tryParse(_sleepController.text);

    final birthYear = int.tryParse(_birthYearController.text);
    final height = double.tryParse(_heightController.text);
    final weight = double.tryParse(_weightController.text);

    ref
        .read(settingsProvider.notifier)
        .updateSettings(
          heartRate: heartRate,
          activity: activity,
          sleep: sleep,
          birthYear: birthYear,
          height: height,
          weight: weight,
          dietaryPreference: _dietaryPreference,
          activityLevel: _activityLevel,
          openaiBaseUrl: _openaiUrlController.text.trim(),
          openaiModel: _openaiModelController.text.trim(),
          openaiApiKey: _openaiKeyController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(AppLocalizations.of(context)!.settings),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Fehler beim Laden: $e')),
        data: (settings) {
          return PopScope(
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                _saveSettings();
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader('Benutzerprofil'),
                          const SizedBox(height: 16),
                          _buildTargetField(
                            title: 'Geburtsjahr',
                            controller: _birthYearController,
                            icon: Icons.calendar_today,
                            color: ViTrendsTheme.electricBlue,
                          ),
                          const SizedBox(height: 16),
                          _buildTargetField(
                            title: 'Größe (m)',
                            controller: _heightController,
                            icon: Icons.height,
                            color: ViTrendsTheme.electricBlue,
                          ),
                          const SizedBox(height: 16),
                          _buildTargetField(
                            title: 'Gewicht (kg)',
                            controller: _weightController,
                            icon: Icons.scale,
                            color: ViTrendsTheme.electricBlue,
                          ),
                          const SizedBox(height: 16),
                          _buildDietaryPreferenceDropdown(),
                        ],
                      ),
                      if (_isSyncing)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: ViTrendsTheme.mintGreen,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Samsung Health Import'),
                  const SizedBox(height: 16),
                  const Text(
                    'Der Import sucht automatisch im Ordner "Downloads/Samsung Health" nach dem neuesten Export und importiert Schlaf (mit Phasen), Blutdruck und HRV nach Health Connect.',
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _runSamsungHealthHealthImportDefault,
                          icon: const Icon(Icons.download),
                          label: const Text('Import starten'),
                        ),
                      ),
                    ],
                  ),
                  if (_samsungHealthPath != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Benutzerdefinierter Pfad: $_samsungHealthPath',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                  _buildSectionHeader('KI-Anbindung (OpenAI-kompatibel)'),
                  const SizedBox(height: 16),
                  const Text(
                    'Jeder OpenAI-kompatible Dienst (OpenAI, OpenRouter, LM Studio, vLLM ...). Der API-Key wird sicher im Gerätespeicher (Keychain/Keystore) abgelegt. Ohne Konfiguration ist die KI-Funktion nicht verfügbar.',
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    title: 'Base URL',
                    controller: _openaiUrlController,
                    icon: Icons.link,
                    color: ViTrendsTheme.electricBlue,
                  ),
                  const SizedBox(height: 16),
                  _buildModelField(),
                  if (_modelsError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _modelsError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    title: 'API-Key',
                    controller: _openaiKeyController,
                    icon: Icons.lock,
                    color: Colors.deepPurpleAccent,
                    obscure: true,
                    obscureToggle: true,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isLoadingModels
                              ? null
                              : _testOpenAiConnection,
                          icon: _isLoadingModels
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.hub),
                          label: Text(
                            _isLoadingModels
                                ? 'Lade Modelle...'
                                : 'Verbindung testen',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ViTrendsTheme.electricBlue
                                .withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Zielwerte'),
                  const SizedBox(height: 16),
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
                  _buildActivityLevelDropdown(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(height: 2, width: 40, color: ViTrendsTheme.electricBlue),
      ],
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
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      decoration: InputDecoration(
        labelText: title,
        labelStyle: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color
              ?.withValues(alpha: 0.7),
        ),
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

  Widget _buildTextField({
    required String title,
    required TextEditingController controller,
    required IconData icon,
    required Color color,
    bool obscure = false,
    bool obscureToggle = false,
  }) {
    final bool isObscured = obscureToggle ? _isApiKeyObscured : obscure;
    return TextField(
      controller: controller,
      obscureText: isObscured,
      // Explizit Text-/URL-Tastatur: nie eine Ziffern-Tastatur erzwingen.
      keyboardType: TextInputType.text,
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      decoration: InputDecoration(
        labelText: title,
        labelStyle: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color
              ?.withValues(alpha: 0.7),
        ),
        prefixIcon: Icon(icon, color: color),
        suffixIcon: obscureToggle
            ? IconButton(
                key: const Key('toggle_api_key_visibility'),
                icon: Icon(
                  isObscured ? Icons.visibility : Icons.visibility_off,
                  color: color,
                ),
                tooltip: isObscured ? 'API-Key anzeigen' : 'API-Key verbergen',
                onPressed: () {
                  setState(() {
                    _isApiKeyObscured = !_isApiKeyObscured;
                  });
                },
              )
            : null,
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

  /// Modell-Feld: Drop-Down mit den von GET {base_url}/models geladenen
  /// Modell-IDs. Solange keine Liste vorhanden ist (oder der Abruf fehlschlug),
  /// bleibt das Feld manuell beschreibbar.
  Widget _buildModelField() {
    if (_availableModels.isEmpty) {
      return _buildTextField(
        title: 'Modell',
        controller: _openaiModelController,
        icon: Icons.smart_toy,
        color: ViTrendsTheme.mintGreen,
      );
    }

    return DropdownButtonFormField<String>(
      initialValue:
          _selectedModel != null && _availableModels.contains(_selectedModel)
          ? _selectedModel
          : null,
      isExpanded: true,
      dropdownColor: Theme.of(context).cardTheme.color,
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      hint: const Text('Modell wählen'),
      decoration: InputDecoration(
        labelText: 'Modell',
        labelStyle: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color
              ?.withValues(alpha: 0.7),
        ),
        prefixIcon: const Icon(Icons.smart_toy, color: ViTrendsTheme.mintGreen),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: ViTrendsTheme.mintGreen.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: ViTrendsTheme.mintGreen),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: _availableModels.map((modelId) {
        return DropdownMenuItem<String>(
          value: modelId,
          child: Text(modelId, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedModel = value;
            _openaiModelController.text = value;
          });
        }
      },
    );
  }

  Widget _buildDietaryPreferenceDropdown() {
    return DropdownButtonFormField<DietaryPreference>(
      initialValue: _dietaryPreference,
      dropdownColor: Theme.of(context).cardTheme.color,
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      decoration: InputDecoration(
        labelText: 'Ernährungsweise',
        labelStyle: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color
              ?.withValues(alpha: 0.7),
        ),
        prefixIcon: const Icon(
          Icons.restaurant_menu,
          color: ViTrendsTheme.mintGreen,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: ViTrendsTheme.mintGreen.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: ViTrendsTheme.mintGreen),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: DietaryPreference.values.map((pref) {
        return DropdownMenuItem<DietaryPreference>(
          value: pref,
          child: Text(pref.label),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _dietaryPreference = value;
          });
        }
      },
    );
  }

  Widget _buildActivityLevelDropdown() {
    return DropdownButtonFormField<ActivityLevel>(
      initialValue: _activityLevel,
      dropdownColor: Theme.of(context).cardTheme.color,
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      decoration: InputDecoration(
        labelText: 'Aktivitätslevel',
        labelStyle: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color
              ?.withValues(alpha: 0.7),
        ),
        prefixIcon: const Icon(
          Icons.directions_run,
          color: Colors.orangeAccent,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.orangeAccent.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.orangeAccent),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: ActivityLevel.values.map((level) {
        return DropdownMenuItem<ActivityLevel>(
          value: level,
          child: Text(level.label),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _activityLevel = value;
          });
        }
      },
    );
  }
}
