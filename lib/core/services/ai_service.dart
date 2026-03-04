import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

import 'dart:convert';
import 'dart:io';
import '../../domain/models/nutrition_result.dart';
import '../providers/settings_provider.dart';

class AiService {
  late final GenerativeModel _model;

  AiService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      debugPrint('No \$GEMINI_API_KEY environment variable provided.');
      // Handle missing API key gracefully, or throw an exception if required
    }

    final modelName = dotenv.env['GEMINI_MODEL'] ?? 'gemma-3-27b-it';
    _model = GenerativeModel(model: modelName, apiKey: apiKey ?? '');
  }

  /// Generates text from a simple prompt string.
  Future<String?> generateText(String prompt) async {
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text;
    } catch (e) {
      debugPrint('Error generating text with Gemini: \$e');
      return null;
    }
  }

  /// Generates a response from a multi-turn chat history or multi-part content.
  Future<String?> generateContent(List<Content> contents) async {
    try {
      final response = await _model.generateContent(contents);
      return response.text;
    } catch (e) {
      debugPrint('Error generating content with Gemini: \$e');
      return null;
    }
  }

  /// Analyzes a food image and returns nutritional information.
  Future<NutritionResult?> analyzeFoodImage(
    String imagePath, {
    DietaryPreference? dietaryPreference,
  }) async {
    try {
      final bytes = await File(imagePath).readAsBytes();

      final preferenceText = dietaryPreference != null
          ? 'The user has a ${dietaryPreference.label} dietary preference. Please take this into consideration if the food is ambiguous.'
          : '';

      final prompt =
          '''
      Analyze this image of food. Identify the food and estimate its nutritional value per serving.
      If the image shows a portion or pieces of a larger item (e.g., specific pieces of a chocolate bar), calculate the nutritional value ONLY for the specific portion/pieces shown in the image, NOT for the entire item.
      $preferenceText
      
      Return the result STRICTLY as a JSON object with the following keys and types.
      Use null if you cannot reasonably estimate a micronutrient.
      - "name": String (the name of the recognized food or meal)
      - "kcal": double (estimated kilocalories / Energie)
      - "protein": double (estimated protein in grams / Eiweiß)
      - "fat": double (estimated total fat in grams / Gesamt Fett)
      - "carbs": double (estimated total carbohydrates in grams / Gesamt Kohlenhydrate)
      - "calcium": double or null (estimated calcium in grams / Kalzium)
      - "cholesterol": double or null (estimated cholesterol in grams / Cholesterin)
      - "dietaryFiber": double or null (estimated dietary fiber in grams / Ballaststoffe)
      - "iron": double or null (estimated iron in mg / Eisen)
      - "potassium": double or null (estimated potassium in grams / Kalium)
      - "saturatedFat": double or null (estimated saturated fat in grams / Gesättigte Fette)
      - "sugar": double or null (estimated sugar in grams / Zucker)
      - "vitaminA": double or null (estimated Vitamin A in mg)
      - "vitaminC": double or null (estimated Vitamin C in mg)
      - "vitaminD": double or null (estimated Vitamin D in mg)
      - "vitaminE": double or null (estimated Vitamin E in mg)
      - "vitaminB12": double or null (estimated Vitamin B12 in mg)
      - "vitaminB6": double or null (estimated Vitamin B6 in mg)
      - "vitaminK": double or null (estimated Vitamin K in mg)
      - "zinc": double or null (estimated zinc in mg / Zink)
      
      Do not include any other text, markdown formatting, or explanations. Just the raw JSON object.
      ''';

      final response = await _model.generateContent([
        Content.text(prompt),
        Content.data('image/jpeg', bytes),
      ]);

      final textResult = response.text;
      if (textResult == null || textResult.isEmpty) return null;

      // Clean up the text to ensure it's valid JSON (sometimes models wrap in ```json)
      String cleanJson = textResult;
      if (cleanJson.startsWith('```json')) {
        cleanJson = cleanJson
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
      } else if (cleanJson.startsWith('```')) {
        cleanJson = cleanJson.replaceAll('```', '').trim();
      }

      final Map<String, dynamic> jsonMap = jsonDecode(cleanJson);

      // Convert mg to g for specific micronutrients
      final keysToConvert = [
        'iron',
        'vitaminA',
        'vitaminC',
        'vitaminD',
        'vitaminE',
        'vitaminB12',
        'vitaminB6',
        'vitaminK',
        'zinc',
      ];

      for (final key in keysToConvert) {
        if (jsonMap.containsKey(key) && jsonMap[key] != null) {
          final value = jsonMap[key];
          if (value is num) {
            jsonMap[key] = value / 1000.0;
          }
        }
      }

      return NutritionResult.fromJson(jsonMap);
    } catch (e) {
      debugPrint('Error analyzing food image: \$e');
      return null;
    }
  }
}
