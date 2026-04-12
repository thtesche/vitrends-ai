import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';

import '../services/ollama_service.dart';
import 'settings_provider.dart';

/// Provides a single instance of AiService across the app.
final aiServiceProvider = Provider<AiService>((ref) {
  final settings = ref.watch(settingsProvider).value;
  return AiService(
    ollamaService: OllamaService(),
    ollamaBaseUrl: settings?.ollamaBaseUrl,
  );
});

/// A simple example provider that could hold the state of a chat conversation,
/// or the result of a single AI generation.
/// This will be expanded later as the UI requires specific state.
final aiTextGenerationProvider = FutureProvider.family<String?, String>((
  ref,
  prompt,
) async {
  final aiService = ref.read(aiServiceProvider);
  return await aiService.generateText(prompt);
});
