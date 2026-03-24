import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/ai_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/vitrends_theme.dart';
import '../../domain/models/nutrition_result.dart';
import '../../core/providers/refinement_provider.dart';
import '../../core/services/favorite_dish_service.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../core/providers/nutrition_provider.dart';

class FoodScannerPage extends ConsumerStatefulWidget {
  final String? imagePath;
  const FoodScannerPage({super.key, this.imagePath});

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

  @override
  void dispose() {
    _refineController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _currentImagePath = widget.imagePath;
    if (_currentImagePath != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _analyzeImage();
      });
    }
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (image != null) {
      setState(() {
        _currentImagePath = image.path;
        _analysisResult = null;
        _errorMessage = null;
      });
      debugPrint('FoodScanner: Photo taken, path =${image.path}');
      _analyzeImage();
    }
  }

  Future<void> _analyzeImage({
    String? extraInfo,
    String? previousResultName,
  }) async {
    if (_currentImagePath == null) return;

    debugPrint('FoodScanner: Starting _analyzeImage()');
    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
      _errorMessage = null;
    });

    try {
      final settingsAsync = ref.read(settingsProvider);
      final dietaryPref = settingsAsync.value?.dietaryPreference;

      debugPrint('FoodScanner: Calling AI service...');
      final aiService = ref.read(aiServiceProvider);
      final result = await aiService.analyzeFoodImage(
        _currentImagePath!,
        dietaryPreference: dietaryPref,
        additionalContext: extraInfo,
        previousResultName: previousResultName,
      );

      debugPrint(
        'FoodScanner: AI service returned successfully. result is null? ${result == null}',
      );
      setState(() {
        _isAnalyzing = false;
        _analysisResult = result;
        if (result == null) {
          _errorMessage = 'KI gab kein Ergebnis zurück (NULL).';
        }
      });

      if (result == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Konnte Bild nicht analysieren (NULL).'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e, st) {
      debugPrint('FoodScanner: Exception caught in _analyzeImage: $e\n$st');
      setState(() {
        _isAnalyzing = false;
        _analysisResult = null;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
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
                                'Analyse verfeinern',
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
                              hintText: 'Was möchtest du ergänzen?',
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
                              child: const Text(
                                'Analyse starten',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Häufige Ergänzungen:',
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
                                  return const Text(
                                    'Noch keine Wörter vorhanden.',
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
                                                      Theme.of(
                                                            context,
                                                          ).brightness ==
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
                              error: (e, _) => Text('Fehler: $e'),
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
                              const Text(
                                'KI analysiert dein Foto...',
                                style: TextStyle(fontSize: 18),
                              ),
                              const SizedBox(height: 24),
                              const CircularProgressIndicator(
                                color: ViTrendsTheme.electricBlue,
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
                                                  color: Theme.of(
                                                    context,
                                                  ).textTheme.titleLarge?.color,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                _analysisResult!.isMainMeal
                                                    ? 'Hauptmahlzeit'
                                                    : 'Snack',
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
                                          label: const Text('Anpassen'),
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
                                      'Kalorien: ${_analysisResult!.kcal} kcal',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color
                                            ?.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    Text(
                                      'Protein: ${_analysisResult!.protein} g',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color
                                            ?.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    Text(
                                      'Fett gesamt: ${_analysisResult!.fat} g',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color
                                            ?.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    Text(
                                      'Kohlenhydrate gesamt: ${_analysisResult!.carbs} g',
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
                                        '  davon Zucker: ${_analysisResult!.sugar} g',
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
                                        'Ballaststoffe: ${_analysisResult!.dietaryFiber} g',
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
                                      'Mikronährstoffe:',
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).textTheme.titleSmall?.color,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    ...[
                                      if (_analysisResult!.calcium != null)
                                        'Kalzium: ${_analysisResult!.calcium} mg',
                                      if (_analysisResult!.iron != null)
                                        'Eisen: ${_analysisResult!.iron} mg',
                                      if (_analysisResult!.potassium != null)
                                        'Kalium: ${_analysisResult!.potassium} mg',
                                      if (_analysisResult!.zinc != null)
                                        'Zink: ${_analysisResult!.zinc} mg',
                                      if (_analysisResult!.vitaminC != null)
                                        'Vitamin C: ${_analysisResult!.vitaminC} mg',
                                      if (_analysisResult!.caffeine != null)
                                        'Koffein: ${_analysisResult!.caffeine} mg',
                                      if (_analysisResult!.water != null &&
                                          _analysisResult!.water! > 0)
                                        'Wasser: ${_analysisResult!.water!.toStringAsFixed(0)} ml',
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
                                  ],
                                ),
                              ),
                            ] else ...[
                              Text(
                                _errorMessage ??
                                    'Konnte Bild nicht analysieren.',
                                style: const TextStyle(color: Colors.redAccent),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _takePhoto,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Neu'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey.withValues(
                                        alpha: 0.3,
                                      ),
                                      foregroundColor: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton.icon(
                                    onPressed: _analyzeImage,
                                    icon: const Icon(Icons.auto_awesome),
                                    label: const Text('Erneut versuchen'),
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
                              SwitchListTile(
                                value: _saveAsFavoriteDish,
                                onChanged: (val) {
                                  setState(() {
                                    _saveAsFavoriteDish = val;
                                  });
                                },
                                title: const Text(
                                  'Als Favorit merken',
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
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 16.0,
                                  left: 16,
                                  right: 16,
                                ),
                                child: Row(
                                  children: [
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
                                        child: const Text('Neu'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => context.pop(),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red
                                              .withValues(alpha: 0.6),
                                          foregroundColor: Colors.black87,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                        ),
                                        child: const Text('Abbrechen'),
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
                                            await healthData.saveNutritionData(
                                              _analysisResult!,
                                            );
                                          } catch (e) {
                                            // TODO: Handle error
                                            debugPrint(
                                              'Error saving nutrition data: $e',
                                            );
                                          }

                                          // 1b. Record water intake if found
                                          if (_analysisResult!.water != null &&
                                              _analysisResult!.water! > 0) {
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

                                          if (context.mounted) {
                                            ref.invalidate(nutritionProvider);
                                            ref.invalidate(
                                              nutritionDetailProvider,
                                            );
                                            // hydrationGoalProvider watches nutritionProvider.future
                                            // and should auto-invalidate.

                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  _saveAsFavoriteDish
                                                      ? 'Analyse & Favorit gespeichert'
                                                      : 'Analyse gespeichert',
                                                ),
                                                backgroundColor:
                                                    ViTrendsTheme.mintGreen,
                                              ),
                                            );
                                            context.pop();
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
                                        child: const Text('Speichern'),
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
                    'Bereit für dein Essen?',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).textTheme.titleLarge?.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Mache ein Foto von deinem Gericht, um Kalorien und Nährwerte automatisch zu bestimmen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  ElevatedButton.icon(
                    onPressed: _takePhoto,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Kamera öffnen'),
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
}
