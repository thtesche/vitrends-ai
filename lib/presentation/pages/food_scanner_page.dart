import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';

import '../../core/providers/ai_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/vitrends_theme.dart';
import '../../domain/models/nutrition_result.dart';
import '../../core/providers/refinement_provider.dart';
import '../../core/services/favorite_dish_service.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../core/providers/nutrition_provider.dart';
import '../../core/providers/pending_scan_provider.dart';
import '../../data/datasources/favorite_dish_db.dart';
import '../../core/services/cancel_token.dart';
import '../../core/services/app_log_service.dart';

class FoodScannerPage extends ConsumerStatefulWidget {
  final String? imagePath;
  final int? pendingScanId;
  final DateTime? createdAt;

  const FoodScannerPage({
    super.key,
    this.imagePath,
    this.pendingScanId,
    this.createdAt,
  });

  @override
  ConsumerState<FoodScannerPage> createState() => _FoodScannerPageState();
}

class _FoodScannerPageState extends ConsumerState<FoodScannerPage> {
  String? _currentImagePath;
  bool _isAnalyzing = false;
  NutritionResult? _analysisResult;
  String? _errorMessage;
  final _refineController = TextEditingController();
  bool _saveAsFavoriteDish = false;
  String _thinkingText = '';

  int? _activePendingScanId;
  DateTime? _activeCreatedAt;
  CancelToken? _analysisCancelToken;

  @override
  void dispose() {
    _analysisCancelToken?.cancel();
    _refineController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _currentImagePath = widget.imagePath;
    _activePendingScanId = widget.pendingScanId;
    _activeCreatedAt = widget.createdAt;

    if (_currentImagePath != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Vor der Analyse persistieren, damit der Scan einen Prozess-
        // Kill überlebt (Task weggewischt, Samsung-Freezer etc.).
        await _persistActiveScan();
        if (mounted) _analyzeImage();
      });
    }
  }

  /// Bild in dauerhaften Speicher kopieren und als Pending-Scan erfassen,
  /// falls dies noch nicht passiert ist. Setzt die aktiven Scan-Felder,
  /// damit Speichern/Abbrochen den Eintrag sauber aufräumen.
  Future<void> _persistActiveScan() async {
    if (_currentImagePath == null || _activePendingScanId != null) return;
    final service = ref.read(pendingScanServiceProvider);
    final scan = await service.persistScanIfNeeded(_currentImagePath!);
    if (scan == null || !mounted) return;
    setState(() {
      _activePendingScanId = scan.id;
      _activeCreatedAt = scan.createdAt;
      _currentImagePath = scan.imagePath;
    });
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final XFile? image;
    try {
      image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
    } catch (e, st) {
      AppLogService.instance.error('FoodScanner', e, st);
      return;
    }
    if (image != null) {
      if (!mounted) return;
      // Vorherigen (nun ersetzen) Pending-Eintrag aufräumen.
      if (_activePendingScanId != null) {
        final service = ref.read(pendingScanServiceProvider);
        await service.deletePendingScan(
          PendingFoodScan(
            id: _activePendingScanId,
            imagePath: _currentImagePath!,
            createdAt: _activeCreatedAt ?? DateTime.now(),
          ),
        );
      }
      setState(() {
        _analysisCancelToken?.cancel();
        _analysisCancelToken = null;
        _currentImagePath = image!.path;
        _activePendingScanId = null;
        _activeCreatedAt = null;
        _analysisResult = null;
        _errorMessage = null;
      });
      debugPrint('FoodScanner: Photo taken, path =${image.path}');
      AppLogService.instance.info(
        'FoodScanner',
        'Foto aufgenommen: ${image.path}',
      );
      await _persistActiveScan();
      _analyzeImage();
    }
  }

  Future<void> _analyzeImage({
    String? extraInfo,
    String? previousResultName,
  }) async {
    if (_currentImagePath == null) return;

    debugPrint('FoodScanner: Starting _analyzeImage()');
    _analysisCancelToken?.cancel();
    _analysisCancelToken = CancelToken();

    if (!mounted) return;
    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
      _errorMessage = null;
      _thinkingText = '';
    });

    try {
      final settingsAsync = ref.read(settingsProvider);
      final dietaryPref = settingsAsync.value?.dietaryPreference;

      debugPrint('FoodScanner: Calling AI service...');
      AppLogService.instance.info('FoodScanner', 'KI-Analyse gestartet');
      final aiService = ref.read(aiServiceProvider);
      final result = await aiService
          .analyzeFoodImage(
            _currentImagePath!,
            dietaryPreference: dietaryPref,
            additionalContext: extraInfo,
            previousResultName: previousResultName,
            cancelToken: _analysisCancelToken,
            onThinking: (text) {
              if (mounted) {
                setState(() {
                  _thinkingText = text;
                });
              }
            },
          )
          // Harte Obergrenze: damit ein Hänger nie wieder unbemerkt bleibt.
          .timeout(const Duration(seconds: 180));

      debugPrint(
        'FoodScanner: AI service returned successfully. result is null? ${result == null}',
      );
      AppLogService.instance.info(
        'FoodScanner',
        'KI-Analyse abgeschlossen, Ergebnis null? ${result == null}',
      );
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _analysisResult = result;
        if (result == null) {
          _errorMessage = AppLocalizations.of(context)!.foodScannerError;
        }
      });

      if (result == null && mounted) {
        AppLogService.instance.recordScanFailure(
          stage: 'analysis',
          imagePath: _currentImagePath,
          error: 'KI-Antwort war null (leeres/ungültiges Ergebnis)',
          details: {'additionalContext': extraInfo},
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.foodScannerError),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e, st) {
      if (e is OperationCancelledException) {
        debugPrint('FoodScanner: Analysis was cancelled.');
        return;
      }
      debugPrint('FoodScanner: Exception caught in _analyzeImage: $e\n$st');
      AppLogService.instance.error('FoodScanner', e, st);
      AppLogService.instance.recordScanFailure(
        stage: 'analysis_exception',
        imagePath: _currentImagePath,
        error: e,
        stack: st,
        details: {'additionalContext': extraInfo},
      );
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _analysisResult = null;
        _errorMessage = AppLocalizations.of(context)!.foodScannerError;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.foodScannerError),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _saveForLater() async {
    if (_currentImagePath == null) return;
    final service = ref.read(pendingScanServiceProvider);

    // If it's already a pending scan, we don't need to re-save it,
    // it's already in the DB. We just pop.
    if (_activePendingScanId == null) {
      await service.savePendingScan(_currentImagePath!);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.foodScannerSaveForLaterSuccess,
          ),
          backgroundColor: ViTrendsTheme.electricBlue,
        ),
      );
      ref.invalidate(pendingScansProvider);
      if (_activePendingScanId != null) {
        _processNextOrPop();
      } else {
        context.pop();
      }
    }
  }

  Future<void> _processNextOrPop() async {
    ref.invalidate(pendingScansProvider);
    final pendingScans = await ref.read(pendingScansProvider.future);

    if (pendingScans.isNotEmpty && mounted) {
      final next = pendingScans.first;
      setState(() {
        _currentImagePath = next.imagePath;
        _activePendingScanId = next.id;
        _activeCreatedAt = next.createdAt;
        _analysisResult = null;
        _errorMessage = null;
      });
      _analyzeImage();
    } else if (mounted) {
      context.pop();
    }
  }

  void _showRefineSheet() {
    // We no longer clear the controller so the user can see/edit previous info
    final scrollController = ScrollController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final wordsAsync = ref.watch(refinementWordsProvider);

            return StatefulBuilder(
              builder: (context, setModalState) {
                return Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height,
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.refineAnalysis,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _refineController,
                            autofocus: false,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!
                                  .refineHint,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              fillColor: ViTrendsTheme.electricBlue.withValues(
                                alpha: 0.05,
                              ),
                              filled: true,
                            ),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                final fullText = _refineController.text.trim();
                                if (fullText.isNotEmpty) {
                                  // Update heatmap for all words used
                                  final words = fullText.split(' ');
                                  for (final w in words) {
                                    if (w.length > 2) {
                                      await ref
                                          .read(
                                            refinementWordsProvider.notifier,
                                          )
                                          .incrementWord(w);
                                    }
                                  }
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    _analyzeImage(
                                      extraInfo: fullText,
                                      previousResultName: _analysisResult?.name,
                                    );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ViTrendsTheme.electricBlue,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                AppLocalizations.of(context)!.startAnalysis,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            AppLocalizations.of(context)!.frequentAdditions,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: wordsAsync.when(
                              data: (wordsMap) {
                                if (wordsMap.isEmpty) {
                                  return Text(
                                    AppLocalizations.of(context)!.noWordsYet,
                                  );
                                }

                                // Sort by count and take top 50
                                final sortedEntries = wordsMap.entries.toList()
                                  ..sort((a, b) => b.value.compareTo(a.value));
                                final topWords = sortedEntries
                                    .take(50)
                                    .toList();

                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    scrollbarTheme: ScrollbarThemeData(
                                      thumbColor: WidgetStateProperty.all(
                                        ViTrendsTheme.electricBlue,
                                      ),
                                    ),
                                  ),
                                  child: Scrollbar(
                                    controller: scrollController,
                                    thumbVisibility: true,
                                    child: SingleChildScrollView(
                                      controller: scrollController,
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: topWords.map((entry) {
                                          final word = entry.key;
                                          const double fontSize = 16;

                                          return GestureDetector(
                                            onTap: () async {
                                              final currentText =
                                                  _refineController.text.trim();
                                              if (currentText.isEmpty) {
                                                _refineController.text =
                                                    '$word ';
                                              } else if (!currentText.contains(
                                                word,
                                              )) {
                                                _refineController.text =
                                                    '$currentText $word ';
                                              }
                                              // Move cursor to end
                                              _refineController.selection =
                                                  TextSelection.fromPosition(
                                                    TextPosition(
                                                      offset: _refineController
                                                          .text
                                                          .length,
                                                    ),
                                                  );

                                              await ref
                                                  .read(
                                                    refinementWordsProvider
                                                        .notifier,
                                                  )
                                                  .incrementWord(word);
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 14,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: ViTrendsTheme
                                                    .electricBlue
                                                    .withValues(alpha: 0.15),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: ViTrendsTheme
                                                      .electricBlue,
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: Text(
                                                word,
                                                style: TextStyle(
                                                  fontSize: fontSize,
                                                  color:
                                                      Theme.of(context)
                                                              .brightness ==
                                                          Brightness.dark
                                                      ? ViTrendsTheme
                                                            .electricBlue
                                                      : Colors.black,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              loading: () => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              error: (e, _) => Text(
                                AppLocalizations.of(context)!
                                    .errorWithMessage(e.toString()),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_currentImagePath != null)
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          top: 80,
                        ), // offset for appbar
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.file(
                                File(_currentImagePath!),
                                width: MediaQuery.of(context).size.width * 0.7,
                                height: MediaQuery.of(context).size.width * 0.7,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (_isAnalyzing) ...[
                              Text(
                                AppLocalizations.of(context)!.aiAnalyzingPhoto,
                                style: TextStyle(fontSize: 18),
                              ),
                              const SizedBox(height: 24),
                              const CircularProgressIndicator(
                                color: ViTrendsTheme.electricBlue,
                              ),
                              if (_thinkingText.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: ViTrendsTheme.electricBlue
                                          .withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: ViTrendsTheme.electricBlue
                                            .withValues(alpha: 0.1),
                                      ),
                                    ),
                                    constraints: const BoxConstraints(
                                      maxHeight: 200,
                                    ),
                                    child: SingleChildScrollView(
                                      reverse: true,
                                      child: Text(
                                        _thinkingText,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.color
                                              ?.withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _analysisCancelToken?.cancel();
                                    _analysisCancelToken = null;
                                    _isAnalyzing = false;
                                    _errorMessage = AppLocalizations.of(
                                      context,
                                    )!.analysisCancelled;
                                  });
                                },
                                icon: const Icon(Icons.close),
                                label: Text(
                                  AppLocalizations.of(context)!.cancel,
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.redAccent,
                                ),
                              ),
                            ] else if (_analysisResult != null) ...[
                              Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardTheme.color,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _analysisResult!.name,
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .titleLarge
                                                      ?.color,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                _analysisResult!.isMainMeal
                                                    ? AppLocalizations.of(
                                                        context,
                                                      )!.mainMeal
                                                    : AppLocalizations.of(
                                                        context,
                                                      )!.snack,
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.color
                                                      ?.withValues(alpha: 0.6),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed: _showRefineSheet,
                                          icon: const Icon(
                                            Icons.edit_note,
                                            size: 20,
                                          ),
                                          label: Text(
                                            AppLocalizations.of(context)!
                                                .adjust,
                                          ),
                                          style: TextButton.styleFrom(
                                            foregroundColor:
                                                ViTrendsTheme.electricBlue,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      AppLocalizations.of(context)!
                                          .caloriesWithValue(
                                            _analysisResult!.kcal.toString(),
                                          ),
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color
                                            ?.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!
                                          .proteinWithValue(
                                            _analysisResult!.protein.toString(),
                                          ),
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color
                                            ?.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!
                                          .totalFatWithValue(
                                            _analysisResult!.fat.toString(),
                                          ),
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color
                                            ?.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!
                                          .totalCarbsWithValue(
                                            _analysisResult!.carbs.toString(),
                                          ),
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color
                                            ?.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    if (_analysisResult!.sugar != null)
                                      Text(
                                        AppLocalizations.of(context)!
                                            .ofWhichSugarWithValue(
                                              _analysisResult!.sugar.toString(),
                                            ),
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color
                                              ?.withValues(alpha: 0.7),
                                        ),
                                      ),
                                    if (_analysisResult!.dietaryFiber != null)
                                      Text(
                                        AppLocalizations.of(context)!
                                            .fiberWithValue(
                                              _analysisResult!.dietaryFiber
                                                  .toString(),
                                            ),
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color
                                              ?.withValues(alpha: 0.7),
                                        ),
                                      ),
                                    const SizedBox(height: 12),
                                    Text(
                                      AppLocalizations.of(context)!
                                          .micronutrientsColon,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.color,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    ...[
                                      if (_analysisResult!.calcium != null)
                                        AppLocalizations.of(
                                          context,
                                        )!.calciumWithValue(
                                          _analysisResult!.calcium.toString(),
                                        ),
                                      if (_analysisResult!.iron != null)
                                        AppLocalizations.of(context)!
                                            .ironWithValue(
                                              _analysisResult!.iron.toString(),
                                            ),
                                      if (_analysisResult!.potassium != null)
                                        AppLocalizations.of(
                                          context,
                                        )!.potassiumWithValue(
                                          _analysisResult!.potassium.toString(),
                                        ),
                                      if (_analysisResult!.zinc != null)
                                        AppLocalizations.of(context)!
                                            .zincWithValue(
                                              _analysisResult!.zinc.toString(),
                                            ),
                                      if (_analysisResult!.vitaminC != null)
                                        AppLocalizations.of(
                                          context,
                                        )!.vitaminCWithValue(
                                          _analysisResult!.vitaminC.toString(),
                                        ),
                                      if (_analysisResult!.vitaminD != null)
                                        AppLocalizations.of(
                                          context,
                                        )!.vitaminDWithValue(
                                          _analysisResult!.vitaminD.toString(),
                                        ),
                                      if (_analysisResult!.caffeine != null)
                                        AppLocalizations.of(
                                          context,
                                        )!.caffeineWithValue(
                                          _analysisResult!.caffeine.toString(),
                                        ),
                                      if (_analysisResult!.water != null &&
                                          _analysisResult!.water! > 0)
                                        AppLocalizations.of(context)!
                                            .waterWithValue(
                                              _analysisResult!.water!
                                                  .toStringAsFixed(0),
                                            ),
                                    ].map(
                                      (t) => Text(
                                        t,
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color
                                              ?.withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ),
                                    if (_analysisResult != null) ...[
                                      const SizedBox(height: 12),
                                      Divider(
                                        height: 1,
                                        thickness: 0.5,
                                        color: Theme.of(context).dividerColor
                                            .withValues(alpha: 0.2),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${AppLocalizations.of(context)!.sourcePrefix}${AppLocalizations.of(context)!.localAiModel(_shortModel(ref.watch(settingsProvider).value?.openaiModel ?? ''))}${_analysisResult!.analysisDuration != null ? AppLocalizations.of(context)!.sourceDuration((_analysisResult!.analysisDuration!.inMilliseconds / 1000).toString()) : ''}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontStyle: FontStyle.italic,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.color
                                              ?.withValues(alpha: 0.5),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ] else ...[
                              Text(
                                _errorMessage ??
                                    AppLocalizations.of(context)!
                                        .foodScannerError,
                                style: const TextStyle(color: Colors.redAccent),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _takePhoto,
                                    icon: const Icon(Icons.refresh),
                                    label: Text(
                                      AppLocalizations.of(context)!.newScan,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey.withValues(
                                        alpha: 0.3,
                                      ),
                                      foregroundColor: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton.icon(
                                    onPressed: _saveForLater,
                                    icon: const Icon(Icons.history),
                                    label: Text(
                                      AppLocalizations.of(context)!.decideLater,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          ViTrendsTheme.electricBlue,
                                      foregroundColor: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                    if (_analysisResult != null)
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: SafeArea(
                          top: false,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Material(
                                type: MaterialType.transparency,
                                color: Theme.of(context)
                                    .scaffoldBackgroundColor,
                                child: SwitchListTile(
                                  value: _saveAsFavoriteDish,
                                  onChanged: (val) {
                                    setState(() {
                                      _saveAsFavoriteDish = val;
                                    });
                                  },
                                  title: Text(
                                    AppLocalizations.of(context)!
                                        .saveAsFavorite,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  activeThumbColor: ViTrendsTheme.electricBlue,
                                  activeTrackColor: ViTrendsTheme.electricBlue
                                      .withValues(alpha: 0.5),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 16.0,
                                  left: 16,
                                  right: 16,
                                ),
                                child: Row(
                                  children: [
                                    if (_activePendingScanId == null)
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _takePhoto,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.grey
                                                .withValues(alpha: 0.3),
                                            foregroundColor: Colors.black87,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                          ),
                                          child: Text(
                                            AppLocalizations.of(context)!
                                                .newLabel,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          final confirmed = await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: Text(
                                                AppLocalizations.of(
                                                  context,
                                                )!.foodScannerDiscardConfirmTitle,
                                              ),
                                              content: Text(
                                                AppLocalizations.of(
                                                  context,
                                                )!.foodScannerDiscardConfirmContent,
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        false,
                                                      ),
                                                  child: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    )!.keep,
                                                  ),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        true,
                                                      ),
                                                  style: TextButton.styleFrom(
                                                    foregroundColor:
                                                        Colors.redAccent,
                                                  ),
                                                  child: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    )!.delete,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirmed == true && mounted) {
                                            if (_activePendingScanId != null) {
                                              final service = ref.read(
                                                pendingScanServiceProvider,
                                              );
                                              await service.deletePendingScan(
                                                PendingFoodScan(
                                                  id: _activePendingScanId,
                                                  imagePath: _currentImagePath!,
                                                  createdAt: _activeCreatedAt!,
                                                ),
                                              );
                                              _processNextOrPop();
                                            } else {
                                              if (context.mounted) {
                                                context.pop();
                                              }
                                            }
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red
                                              .withValues(alpha: 0.6),
                                          foregroundColor: Colors.black87,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                        ),
                                        child: Text(
                                          AppLocalizations.of(context)!.cancel,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      flex: 2,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          final messenger =
                                              ScaffoldMessenger.of(context);

                                          // 1. Always save to Health
                                          final healthData = ref.read(
                                            healthDataSourceProvider,
                                          );
                                          try {
                                            // Special logic for pending scans: we need to allow saving with the old timestamp
                                            // Since health package's writeMeal doesn't explicitly take a date (it uses start/end),
                                            // we adjust start/end to the original time.

                                            // We need to modify healthDataSource.saveNutritionData to accept a date if available.
                                            // Or we just calculate it here.

                                            await healthData.saveNutritionData(
                                              _analysisResult!,
                                              date: _activeCreatedAt,
                                            );
                                          } catch (e) {
                                            debugPrint(
                                              'Error saving nutrition data: $e',
                                            );
                                            AppLogService.instance.error(
                                              'FoodScanner',
                                              e,
                                              StackTrace.current,
                                            );
                                          }

                                          // 1b. Record water intake if found
                                          if (_analysisResult!.water != null &&
                                              _analysisResult!.water! > 0) {
                                            // Similar to saveNutritionData, recordWaterIntake might need a date.
                                            // But for now let's stick to current if not supported.
                                            await healthData.recordWaterIntake(
                                              _analysisResult!.water! /
                                                  1000.0, // ml to liters
                                            );
                                          }

                                          // 2. Conditionally save as standard dish
                                          if (_saveAsFavoriteDish) {
                                            final dishService =
                                                FavoriteDishService();
                                            await dishService
                                                .saveAsFavoriteDish(
                                                  result: _analysisResult!,
                                                  originalImagePath:
                                                      _currentImagePath!,
                                                );
                                          }

                                          // 3. If it was a pending scan, delete it
                                          if (_activePendingScanId != null) {
                                            final service = ref.read(
                                              pendingScanServiceProvider,
                                            );
                                            await service.deletePendingScan(
                                              PendingFoodScan(
                                                id: _activePendingScanId,
                                                imagePath: _currentImagePath!,
                                                createdAt: _activeCreatedAt!,
                                              ),
                                            );
                                          }

                                          if (context.mounted) {
                                            ref.invalidate(nutritionProvider);
                                            ref.invalidate(
                                              nutritionDetailProvider,
                                            );

                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  _saveAsFavoriteDish
                                                      ? AppLocalizations.of(
                                                          context,
                                                        )!.analysisAndFavoriteSaved
                                                      : AppLocalizations.of(
                                                          context,
                                                        )!.analysisSaved,
                                                ),
                                                backgroundColor:
                                                    ViTrendsTheme.mintGreen,
                                              ),
                                            );

                                            if (_activePendingScanId != null) {
                                              _processNextOrPop();
                                            } else {
                                              context.pop();
                                            }
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              ViTrendsTheme.electricBlue,
                                          foregroundColor: Colors.black,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                        ),
                                        child: Text(
                                          AppLocalizations.of(context)!.save,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              )
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.camera_alt_outlined,
                    size: 100,
                    color: ViTrendsTheme.electricBlue,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)!.readyForFood,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).textTheme.titleLarge?.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      AppLocalizations.of(context)!.foodScannerIntro,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color
                            ?.withValues(alpha: 0.7),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  ElevatedButton.icon(
                    onPressed: _takePhoto,
                    icon: const Icon(Icons.camera_alt),
                    label: Text(AppLocalizations.of(context)!.openCamera),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ViTrendsTheme.electricBlue,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Shortens a model identifier for compact display (last path segment,
  /// truncated).
  String _shortModel(String model) {
    if (model.isEmpty) return '—';
    final last = model.split('/').last;
    return last.length > 24 ? '${last.substring(0, 24)}…' : last;
  }
}
