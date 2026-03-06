import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/ai_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/vitrends_theme.dart';
import '../../data/datasources/local_health_datasource.dart';
import '../../domain/models/nutrition_result.dart';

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

  Future<void> _analyzeImage() async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color:
                Theme.of(context).appBarTheme.iconTheme?.color ??
                Colors.black87,
          ),
          onPressed: () => context.pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Image.asset(
              'assets/images/food_scanner_icon.png',
              height: 52,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).scaffoldBackgroundColor,
              ViTrendsTheme.electricBlue.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_currentImagePath != null)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 56), // Offset for appbar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(
                        File(_currentImagePath!),
                        width: MediaQuery.of(context).size.width * 0.6,
                        height: MediaQuery.of(context).size.width * 0.6,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_isAnalyzing) ...[
                      const Text(
                        'KI analysiert dein Foto...',
                        style: TextStyle(
                          color: ViTrendsTheme.mintGreen,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const CircularProgressIndicator(
                        color: ViTrendsTheme.electricBlue,
                      ),
                    ] else if (_analysisResult != null) ...[
                      Expanded(
                        child: SingleChildScrollView(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardTheme.color,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                  style: const TextStyle(
                                    color: ViTrendsTheme.mintGreen,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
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
                        ),
                      ),
                      const SizedBox(height: 16),
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: _takePhoto,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.withValues(
                                    alpha: 0.3,
                                  ),
                                  foregroundColor: Colors.black87,
                                ),
                                child: const Text('Neu'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => context.pop(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.withValues(
                                    alpha: 0.6,
                                  ),
                                  foregroundColor: Colors.black87,
                                ),
                                child: const Text('Abbrechen'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  final healthData = LocalHealthDataSource();
                                  await healthData.saveNutritionData(
                                    _analysisResult!,
                                  );
                                  if (context.mounted) {
                                    messenger.showSnackBar(
                                      const SnackBar(
                                        content: Text('Nährwerte gespeichert!'),
                                        backgroundColor:
                                            ViTrendsTheme.mintGreen,
                                      ),
                                    );
                                    context.pop();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ViTrendsTheme.electricBlue,
                                  foregroundColor: Colors.black,
                                ),
                                child: const Text('Speichern'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        _errorMessage ?? 'Konnte Bild nicht analysieren.',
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
                              backgroundColor: ViTrendsTheme.electricBlue,
                              foregroundColor: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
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
