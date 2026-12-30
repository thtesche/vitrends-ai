import 'dart:async';

import 'package:flutter/foundation.dart';

import 'cancel_token.dart';
import 'app_log_service.dart';
import 'openai_chat_service.dart';

import 'dart:convert';
import 'dart:io';

import '../../domain/models/nutrition_result.dart';
import '../providers/settings_provider.dart';

/// App-Zielsprache (folgernde App-Locale), unabhaengig vom Geraete-Locale
/// nicht immer identisch; fuer lokalisierte Mahlzeiten-Namen im Scan-Prompt.
String _aiLanguageName() {
  final locales = PlatformDispatcher.instance.locales;
  final code = locales.isNotEmpty ? locales.first.languageCode : 'de';
  return code == 'de' ? 'German' : 'English';
}

class AiService {
  final OpenAiChatService? _openai;

  AiService({OpenAiChatService? openaiService}) : _openai = openaiService;

  /// Wirft eine deutliche Fehlermeldung, wenn kein OpenAI-kompatibler
  /// Anbieter konfiguriert ist.
  OpenAiChatService get _requireOpenai {
    final openai = _openai;
    if (openai == null || !openai.isConfigured) {
      throw Exception(
        'Kein OpenAI-kompatibler Anbieter konfiguriert. '
        'Bitte Base-URL, Modell und API-Key in den Einstellungen hinterlegen.',
      );
    }
    return openai;
  }

  // Lock to ensure only one AI request runs at a time.
  // This prevents overload during parallel calls (e.g., from Dashboard + Cardio).
  Future<void>? _lock;

  /// Wie lange ein wartender Request maximal auf die [_lock] wartet, bevor er
  /// mit einer deutlichen Fehlermeldung abbricht. Verhindert, dass ein einziger
  /// hängender Task alle folgenden Scans ewig blockiert.
  static const maxLockWait = Duration(seconds: 30);

  Future<T> _synchronized<T>(
    Future<T> Function() action, [
    CancelToken? cancelToken,
  ]) async {
    final waitStopwatch = Stopwatch()..start();
    while (_lock != null) {
      if (cancelToken?.isCancelled ?? false) {
        throw OperationCancelledException();
      }
      if (waitStopwatch.elapsed > maxLockWait) {
        AppLogService.instance.error(
          'AiService',
          'Timeout: Warten auf AI-Lock dauerte ${waitStopwatch.elapsed}ms '
              '(vorheriger Task hängt vermutlich).',
        );
        throw Exception(
          'Ein anderer KI-Auftrag hängt (Lock-Warten > ${maxLockWait.inSeconds}s).',
        );
      }
      // Kurze Pause statt busy-await, damit Cancel-Tokens schnell wirken.
      final currentLock = _lock;
      if (currentLock != null) {
        await currentLock.catchError((_) {});
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    if (cancelToken?.isCancelled ?? false) {
      throw OperationCancelledException();
    }

    final completer = Completer<void>();
    _lock = completer.future;
    try {
      return await action();
    } finally {
      completer.complete();
      _lock = null;
    }
  }

  /// Generates text from a simple prompt string.
  Future<String?> generateText(
    String prompt, {
    CancelToken? cancelToken,
  }) async {
    return _synchronized(() async {
      final openai = _requireOpenai;
      debugPrint('Versuche Textgenerierung mit OpenAI-kompatiblem Client...');
      return openai.chat(
        messages: [
          {'role': 'user', 'content': prompt},
        ],
        cancelToken: cancelToken,
      );
    }, cancelToken);
  }

  /// Analyzes a food image and returns nutritional information.
  Future<NutritionResult?> analyzeFoodImage(
    String imagePath, {
    DietaryPreference? dietaryPreference,
    String? additionalContext,
    String? previousResultName,
    CancelToken? cancelToken,
    void Function(String)? onThinking,
  }) async {
    return _synchronized(() async {
      final stopwatch = Stopwatch()..start();
      final bytes = await File(imagePath).readAsBytes();

      String preferenceText = '';
      if (dietaryPreference != null) {
        preferenceText =
            '''
        CRITICAL dietary requirement: The user is ${dietaryPreference.label.toUpperCase()}. 
        You MUST prioritize food identifications that strictly adhere to this dietary preference.
        - If the food looks like a meat-based item but the user is Vegan/Vegetarian, assume it is the plant-based/meat-alternative version (e.g., "Vegan Burger" or "Tofu Pieces").
        - Ensure all estimated ingredients and nutritional values reflect this ${dietaryPreference.label} choice.
        ''';
      }

      final contextText = additionalContext != null
          ? previousResultName != null
                ? 'The previous analysis identified this as "$previousResultName". Additional user context for adjustment: $additionalContext'
                : 'Additional user context: $additionalContext'
          : '';

      final prompt =
          '''
      *** LANGUAGE RULE (STRICT, HIGHEST PRIORITY) ***
      The value of the "name" field MUST be written in $_aiLanguageName - NO English, except for proper nouns (brand names, dish names that are officially English like "Caesar Salad").
      Correct: "Currywurst mit Brot". Wrong: "Currywurst with bread".
      This applies ONLY to "name". ALL JSON keys stay exactly as specified below (English camelCase) and all numeric values stay plain numbers. Do not translate keys, units or numbers.
      *** END LANGUAGE RULE ***

      Analyze this image of food or drink. Identify the item and estimate its nutritional value per serving.

      $preferenceText
      $contextText

      Special Recognition Rules:
      - If you see a glass, bottle, or container with a clear, transparent liquid, assume it is plain water unless there are clear indicators otherwise (like a lemon slice or labels).
      
      Portion Control:
      If the image shows a portion or pieces of a larger item (e.g., specific pieces of a chocolate bar), calculate the nutritional value ONLY for the specific portion/pieces shown in the image, NOT for the entire item.
      
      Return the result STRICTLY as a JSON object with the following keys and types.
      Use null if you cannot reasonably estimate a micronutrient.
      - "name": String (the name of the recognized food or meal)
      - "isMainMeal": boolean (true if this looks like a main meal like breakfast/lunch/dinner, false if it is a snack or side dish)
      - "kcal": double (estimated kilocalories)
      - "protein": double (estimated protein in grams)
      - "fat": double (estimated total fat in grams)
      - "saturatedFat": double or null (estimated saturated fat in grams)
      - "carbs": double (estimated total carbohydrates in grams)
      - "dietaryFiber": double or null (estimated dietary fiber in grams)
      - "calcium": double or null (estimated calcium in mg)
      - "cholesterol": double or null (estimated cholesterol in mg)
      - "iron": double or null (estimated iron in mg)
      - "potassium": double or null (estimated potassium in mg)
      - "sugar": double or null (estimated sugar in grams)
      - "vitaminA": double or null (estimated Vitamin A in mg)
      - "vitaminC": double or null (estimated Vitamin C in mg)
      - "vitaminD": double or null (estimated Vitamin D in mg)
      - "vitaminE": double or null (estimated Vitamin E in mg)
      - "vitaminB12": double or null (estimated Vitamin B12 in mg)
      - "vitaminB6": double or null (estimated Vitamin B6 in mg)
      - "vitaminK": double or null (estimated Vitamin K in mg)
      - "zinc": double or null (estimated zinc in mg)
      - "magnesium": double or null (estimated magnesium in mg)
      - "caffeine": double or null (estimated caffeine in mg)
      - "water": double or null (estimated water content in ml)
      
      Do not include any other text, markdown formatting, or explanations. Just the raw JSON object.
      ''';

      // OpenAI-kompatibler Client (Vision)
      final openai = _requireOpenai;
      try {
        debugPrint('Versuche Bildanalyse mit OpenAI-kompatiblem Client...');
        AppLogService.instance.info(
          'AiService',
          'Bildanalyse: Request wird gesendet (${bytes.length} Bytes).',
        );
        final base64Image = base64Encode(bytes);
        final responseText = await openai.chat(
          messages: [
            {
              'role': 'user',
              'content': [
                {'type': 'text', 'text': prompt},
                {
                  'type': 'image_url',
                  'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
                },
              ],
            },
          ],
          responseMimeType: 'application/json',
          cancelToken: cancelToken,
        );
        AppLogService.instance.info(
          'AiService',
          'Bildanalyse: Antwort in ${stopwatch.elapsedMilliseconds}ms '
              'erhalten.',
        );
        return _parseNutritionResult(
          responseText,
          source: 'OpenAI',
          duration: stopwatch.elapsed,
        );
      } catch (e) {
        if (e is OperationCancelledException) rethrow;
        debugPrint('Fehler bei der Bildanalyse: $e');
        throw Exception('KI Analyse fehlgeschlagen: $e');
      }
    }, cancelToken);
  }

  /// Hilfsmethode zum Parsen des JSON-Results
  NutritionResult? _parseNutritionResult(
    String textResult, {
    String? source,
    Duration? duration,
  }) {
    // Clean up the text to ensure it's valid JSON (find first { and last })
    String cleanJson = textResult;
    final startIndex = cleanJson.indexOf('{');
    final endIndex = cleanJson.lastIndexOf('}');

    if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
      cleanJson = cleanJson.substring(startIndex, endIndex + 1);
    } else {
      throw Exception('Kein JSON im Ergebnis gefunden: $textResult');
    }

    debugPrint('DEBUG: Cleaned AI Response: $cleanJson');
    final Map<String, dynamic> jsonMap = jsonDecode(cleanJson);
    final result = NutritionResult.fromJson(jsonMap);
    return result.copyWith(aiSource: source, analysisDuration: duration);
  }
}
