import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class AiService {
  late final GenerativeModel _model;

  AiService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      debugPrint('No \$GEMINI_API_KEY environment variable provided.');
      // Handle missing API key gracefully, or throw an exception if required
    }
    
    final modelName = dotenv.env['GEMINI_MODEL'] ?? 'gemini-2.5-flash';
    _model = GenerativeModel(
      model: modelName,
      apiKey: apiKey ?? '',
    );
  }

  /// Generates text from a simple prompt string.
  Future<String?> generateText(String prompt) async {
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text;
    } catch (e) {
      debugPrint('Error generating text with Gemini: $e');
      return null;
    }
  }

  /// Generates a response from a multi-turn chat history or multi-part content.
  Future<String?> generateContent(List<Content> contents) async {
    try {
      final response = await _model.generateContent(contents);
      return response.text;
    } catch (e) {
      debugPrint('Error generating content with Gemini: $e');
      return null;
    }
  }
}
