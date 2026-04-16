import 'dart:async';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';
import 'ollama_service.dart';
import 'cancel_token.dart';

import 'dart:convert';
import 'dart:io';
import '../../domain/models/nutrition_result.dart';
import '../providers/settings_provider.dart';
import 'gemini_service.dart';

class AiService {
  final GeminiService _gemini;
  final OllamaService? _ollama;
  final String? _ollamaBaseUrl;

  AiService({
    OllamaService? ollamaService,
    String? ollamaBaseUrl,
    String? apiKey,
    String? modelName,
    GeminiService? geminiService,
  }) : _ollama = ollamaService,
       _ollamaBaseUrl = ollamaBaseUrl,
       _gemini =
           geminiService ??
           GeminiService(
             GenerativeModel(
               model:
                   modelName ??
                   dotenv.env['GEMINI_MODEL'] ??
                   'gemini-3.1-flash-lite-preview',
               apiKey: apiKey ?? dotenv.env['GEMINI_API_KEY'] ?? '',
               generationConfig: GenerationConfig(temperature: 1.0),
             ),
           ) {
    if ((apiKey ?? dotenv.env['GEMINI_API_KEY']) == null) {
      debugPrint('No GEMINI_API_KEY environment variable provided.');
    }
  }

  // Default options for Ollama (mapping from Gemini config)
  Map<String, dynamic> _getOllamaOptions() {
    return {"temperature": 1.0};
  }

  // Lock to ensure only one AI request runs at a time.
  // This prevents overload during parallel calls (e.g., from Dashboard + Cardio).
  Future<void>? _lock;

  Future<T> _synchronized<T>(
    Future<T> Function() action, [
    CancelToken? cancelToken,
  ]) async {
    while (_lock != null) {
      if (cancelToken?.isCancelled ?? false) {
        throw OperationCancelledException();
      }
      await _lock;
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
      // 1. Try Ollama if configured
      if (_ollama != null) {
        try {
          debugPrint('Attempting text generation with Ollama (streaming)...');
          final (content, _) = await _ollama.chat(
            messages: [
              {"role": "user", "content": prompt},
            ],
            options: _getOllamaOptions(),
            manualUrl: _ollamaBaseUrl,
            cancelToken: cancelToken,
          );
          return content;
        } catch (e) {
          if (e is OperationCancelledException) rethrow;
          debugPrint(
            'Ollama text generation failed: $e. Falling back to Gemini.',
          );
        }
      }

      // 2. Fallback to Gemini
      try {
        final stream = _gemini.generateContentStream([Content.text(prompt)]);
        final completeResponse = StringBuffer();

        await for (final chunk in stream) {
          if (cancelToken?.isCancelled ?? false) {
            throw OperationCancelledException();
          }
          completeResponse.write(chunk.text);
        }
        return completeResponse.toString();
      } catch (e) {
        if (e is OperationCancelledException) rethrow;
        debugPrint('Error generating text with Gemini: $e');
        return null;
      }
    }, cancelToken);
  }

  /// Generates a response from a multi-turn chat history or multi-part content.
  Future<String?> generateContent(
    List<Content> contents, {
    CancelToken? cancelToken,
  }) async {
    return _synchronized(() async {
      // 1. Try Ollama if configured
      if (_ollama != null) {
        try {
          debugPrint('Versuche Content-Generierung mit Ollama (Streaming)...');
          final ollamaMessages = contents.map((c) {
            final role = c.role == 'model' ? 'assistant' : 'user';
            final text = c.parts
                .whereType<TextPart>()
                .map((p) => p.text)
                .join('\n');
            return {"role": role, "content": text};
          }).toList();

          final (content, _) = await _ollama.chat(
            messages: ollamaMessages,
            options: _getOllamaOptions(),
            manualUrl: _ollamaBaseUrl,
            cancelToken: cancelToken,
          );
          return content;
        } catch (e) {
          if (e is OperationCancelledException) rethrow;
          debugPrint(
            'Ollama Content-Generierung fehlgeschlagen: $e. Falle auf Gemini zurück.',
          );
        }
      }

      // 2. Fallback to Gemini
      try {
        final stream = _gemini.generateContentStream(contents);
        final completeResponse = StringBuffer();

        await for (final chunk in stream) {
          if (cancelToken?.isCancelled ?? false) {
            throw OperationCancelledException();
          }
          completeResponse.write(chunk.text);
        }
        return completeResponse.toString();
      } catch (e) {
        if (e is OperationCancelledException) rethrow;
        debugPrint('Error generating content with Gemini: $e');
        return null;
      }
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

      // 1. Try Ollama (Vision) if configured
      if (_ollama != null) {
        try {
          debugPrint('Attempting image analysis with Ollama (streaming)...');
          final base64Image = base64Encode(bytes);
          final (responseText, apiDuration) = await _ollama.chat(
            messages: [
              {
                "role": "user",
                "content": prompt,
                "images": [base64Image],
              },
            ],
            options: _getOllamaOptions(),
            manualUrl: _ollamaBaseUrl,
            cancelToken: cancelToken,
            onThinking: onThinking,
          );
          final duration = apiDuration ?? stopwatch.elapsed;
          return _parseNutritionResult(
            responseText,
            source: 'Ollama',
            duration: duration,
          );
        } catch (e) {
          if (e is OperationCancelledException) rethrow;
          debugPrint(
            'Ollama image analysis failed: $e. Falling back to Gemini.',
          );
        }
      }

      // 2. Fallback to Gemini
      try {
        final stream = _gemini.generateContentStream(
          [
            Content.multi([TextPart(prompt), DataPart('image/jpeg', bytes)]),
          ],
          generationConfig: GenerationConfig(
            responseMimeType: 'application/json',
            temperature: 1.0,
          ),
        );

        final completeResponse = StringBuffer();
        await for (final chunk in stream) {
          if (cancelToken?.isCancelled ?? false) {
            throw OperationCancelledException();
          }
          // Note: Full thinking parsing for Gemini can be added here if needed.
          completeResponse.write(chunk.text);
        }

        final duration = stopwatch.elapsed;
        final textResult = completeResponse.toString();
        if (textResult.isEmpty) {
          throw Exception('KI lieferte leeres Ergebnis.');
        }

        return _parseNutritionResult(
          textResult,
          source: 'Cloud',
          duration: duration,
        );
      } catch (e) {
        if (e is OperationCancelledException) rethrow;
        debugPrint('Error analyzing food image with Gemini: $e');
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
