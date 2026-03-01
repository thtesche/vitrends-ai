import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

class AiService {
  late final GenerativeModel _model;

  AiService() {
    // Initialize the GenerativeModel.
    // Ensure you have Vertex AI API enabled in your Firebase/Google Cloud project
    // and that you are on the Blaze plan.
    _model = FirebaseAI.vertexAI().generativeModel(
      model: 'gemini-2.0-flash',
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
