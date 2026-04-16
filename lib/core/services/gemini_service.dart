import 'package:google_generative_ai/google_generative_ai.dart';

/// A wrapper around [GenerativeModel] to make it testable,
/// as [GenerativeModel] is a final class in the SDK.
class GeminiService {
  final GenerativeModel _model;

  GeminiService(this._model);

  Stream<GenerateContentResponse> generateContentStream(
    Iterable<Content> prompt, {
    GenerationConfig? generationConfig,
  }) {
    return _model.generateContentStream(
      prompt,
      generationConfig: generationConfig,
    );
  }
}
