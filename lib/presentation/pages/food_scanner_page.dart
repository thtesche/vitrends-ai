import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/ai_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/vitrends_theme.dart';
import '../../data/datasources/local_health_datasource.dart';

class FoodScannerPage extends ConsumerStatefulWidget {
  final String? imagePath;
  const FoodScannerPage({super.key, this.imagePath});

  @override
  ConsumerState<FoodScannerPage> createState() => _FoodScannerPageState();
}

class _FoodScannerPageState extends ConsumerState<FoodScannerPage> {
  String? _currentImagePath;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _currentImagePath = widget.imagePath;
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
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_currentImagePath == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    final settingsAsync = ref.read(settingsProvider);
    final dietaryPref = settingsAsync.value?.dietaryPreference;

    final aiService = ref.read(aiServiceProvider);
    final result = await aiService.analyzeFoodImage(
      _currentImagePath!,
      dietaryPreference: dietaryPref,
    );

    setState(() {
      _isAnalyzing = false;
    });

    if (result != null) {
      debugPrint('--- AI Food Scanner Result ---');
      debugPrint('Name: ${result.name}');
      debugPrint('Kcal (Energy): ${result.kcal} kcal');
      debugPrint('Protein: ${result.protein} g');
      debugPrint('Fat (Total): ${result.fat} g');
      debugPrint('Carbs (Total): ${result.carbs} g');
      if (result.calcium != null) {
        debugPrint('Calcium: ${result.calcium} mg');
      }
      if (result.cholesterol != null) {
        debugPrint('Cholesterol: ${result.cholesterol} mg');
      }
      if (result.dietaryFiber != null) {
        debugPrint('Dietary Fiber: ${result.dietaryFiber} g');
      }
      if (result.iron != null) {
        debugPrint('Iron: ${result.iron} mg');
      }
      if (result.potassium != null) {
        debugPrint('Potassium: ${result.potassium} mg');
      }
      if (result.saturatedFat != null) {
        debugPrint('Saturated Fat: ${result.saturatedFat} g');
      }
      if (result.sugar != null) {
        debugPrint('Sugar: ${result.sugar} g');
      }
      if (result.vitaminA != null) {
        debugPrint('Vitamin A: ${result.vitaminA} mg');
      }
      if (result.vitaminC != null) {
        debugPrint('Vitamin C: ${result.vitaminC} mg');
      }
      if (result.vitaminD != null) {
        debugPrint('Vitamin D: ${result.vitaminD} mg');
      }
      if (result.vitaminE != null) {
        debugPrint('Vitamin E: ${result.vitaminE} mg');
      }
      if (result.vitaminB12 != null) {
        debugPrint('Vitamin B12: ${result.vitaminB12} mg');
      }
      if (result.vitaminB6 != null) {
        debugPrint('Vitamin B6: ${result.vitaminB6} mg');
      }
      if (result.vitaminK != null) {
        debugPrint('Vitamin K: ${result.vitaminK} mg');
      }
      if (result.zinc != null) {
        debugPrint('Zinc: ${result.zinc} mg');
      }
      debugPrint('------------------------------');

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(result.name),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kalorien: ${result.kcal} kcal'),
                Text('Protein: ${result.protein} g'),
                Text('Fett gesamt: ${result.fat} g'),
                Text('Kohlenhydrate gesamt: ${result.carbs} g'),
                if (result.sugar != null)
                  Text('  davon Zucker: ${result.sugar} g'),
                if (result.dietaryFiber != null)
                  Text('Ballaststoffe: ${result.dietaryFiber} g'),
                const SizedBox(height: 8),
                const Text(
                  'Mikronährstoffe:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                if (result.calcium != null)
                  Text('Kalzium: ${result.calcium} mg'),
                if (result.iron != null) Text('Eisen: ${result.iron} mg'),
                if (result.potassium != null)
                  Text('Kalium: ${result.potassium} mg'),
                if (result.zinc != null) Text('Zink: ${result.zinc} mg'),
                if (result.vitaminC != null)
                  Text('Vitamin C: ${result.vitaminC} mg'),
                // Only showing a subset in the dialog to save space, but all are requested.
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Abbrechen'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  context.pop(); // Close dialog
                  // Simuliere Speichern
                  final healthData = LocalHealthDataSource();
                  await healthData.saveNutritionData(result);
                  if (mounted) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Nährwerte gespeichert! (Debug)'),
                        backgroundColor: ViTrendsTheme.mintGreen,
                      ),
                    );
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
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Konnte Bild nicht analysieren.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'KI Essensbestimmung',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black,
              ViTrendsTheme.electricBlue.withValues(alpha: 0.2),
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(
                        File(_currentImagePath!),
                        width: MediaQuery.of(context).size.width * 0.8,
                        height: MediaQuery.of(context).size.width * 0.8,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Was ist das?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'KI analysiert dein Foto...',
                      style: TextStyle(color: ViTrendsTheme.mintGreen),
                    ),
                    const SizedBox(height: 32),
                    if (_isAnalyzing)
                      const CircularProgressIndicator(
                        color: ViTrendsTheme.electricBlue,
                      )
                    else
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
                              foregroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton.icon(
                            onPressed: _analyzeImage,
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Analysieren'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ViTrendsTheme.electricBlue,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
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
                      color: Colors.white,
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
                        color: Colors.white.withValues(alpha: 0.7),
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
