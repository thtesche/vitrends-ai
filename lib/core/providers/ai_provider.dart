import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ai_service.dart';

import '../services/openai_chat_service.dart';
import 'settings_provider.dart';

/// Provides a single instance of AiService across the app.
///
/// Uses the OpenAI-compatible client when base URL, model and API key are
/// configured; otherwise requests fail with a clear error message.
final aiServiceProvider = Provider<AiService>((ref) {
  final settings = ref.watch(settingsProvider).value;

  OpenAiChatService? openai;
  final baseUrl = settings?.openaiBaseUrl?.trim();
  final model = settings?.openaiModel?.trim();
  final apiKey = settings?.openaiApiKey?.trim();
  if (baseUrl != null &&
      baseUrl.isNotEmpty &&
      model != null &&
      model.isNotEmpty &&
      apiKey != null &&
      apiKey.isNotEmpty) {
    openai = OpenAiChatService(
      baseUrl: baseUrl,
      model: model,
      apiKey: apiKey,
      fallbackBaseUrl: settings?.openaiFallbackBaseUrl?.trim(),
    );
    ref.onDispose(openai.dispose);
  }

  return AiService(openaiService: openai);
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
