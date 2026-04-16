import 'package:vitrends_ai/core/services/gemini_service.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/core/services/ai_service.dart';
import 'package:vitrends_ai/core/services/ollama_service.dart';
import 'package:vitrends_ai/core/services/cancel_token.dart';
import 'package:mocktail/mocktail.dart';

class MockOllamaService extends Mock implements OllamaService {}

class MockGeminiService extends Mock implements GeminiService {}

void main() {
  late AiService aiService;
  late MockOllamaService mockOllama;
  late MockGeminiService mockGemini;

  setUpAll(() async {
    registerFallbackValue(CancelToken());
    registerFallbackValue(GenerationConfig());
  });

  setUp(() {
    mockOllama = MockOllamaService();
    mockGemini = MockGeminiService();
  });

  group('AiService Tests', () {
    test('generateText uses Ollama when available', () async {
      aiService = AiService(
        ollamaService: mockOllama,
        ollamaBaseUrl: 'http://localhost:11434',
        geminiService: mockGemini,
        apiKey: 'test_key',
        modelName: 'test_model',
      );

      when(
        () => mockOllama.chat(
          messages: any(named: 'messages'),
          options: any(named: 'options'),
          manualUrl: any(named: 'manualUrl'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => ('Ollama Response', const Duration(milliseconds: 100)),
      );

      final response = await aiService.generateText('Hello');

      expect(response, 'Ollama Response');
      verify(
        () => mockOllama.chat(
          messages: any(named: 'messages'),
          manualUrl: 'http://localhost:11434',
          options: any(named: 'options'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
    });

    test('generateText falls back to Gemini if Ollama fails', () async {
      aiService = AiService(
        ollamaService: mockOllama,
        geminiService: mockGemini,
        apiKey: 'test_key',
        modelName: 'test_model',
      );

      when(
        () => mockOllama.chat(
          messages: any(named: 'messages'),
          options: any(named: 'options'),
          manualUrl: any(named: 'manualUrl'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenThrow(Exception('Ollama connection failed'));

      // Create a real response object since we can't mock the final class
      // In a real scenario, you'd need to mock the stream or use a fake
      final responseObj = GenerateContentResponse([
        Candidate(
          Content.model([TextPart('Gemini Response')]),
          null,
          null,
          null,
          null,
        ),
      ], null);

      when(
        () => mockGemini.generateContentStream(
          any(),
          generationConfig: any(named: 'generationConfig'),
        ),
      ).thenAnswer((_) => Stream.fromIterable([responseObj]));

      final response = await aiService.generateText('Hello');

      verify(
        () => mockOllama.chat(
          messages: any(named: 'messages'),
          manualUrl: any(named: 'manualUrl'),
          options: any(named: 'options'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);

      expect(response, 'Gemini Response');
    });

    test('Cancellation token stops request', () async {
      aiService = AiService(
        ollamaService: mockOllama,
        geminiService: mockGemini,
        apiKey: 'test_key',
        modelName: 'test_model',
      );
      final token = CancelToken();

      when(
        () => mockOllama.chat(
          messages: any(named: 'messages'),
          options: any(named: 'options'),
          manualUrl: any(named: 'manualUrl'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async {
        // Use a loop to check for cancellation manually in the mock
        for (int i = 0; i < 20; i++) {
          await Future.delayed(const Duration(milliseconds: 10));
          if (token.isCancelled) throw OperationCancelledException();
        }
        return ('Done', const Duration(milliseconds: 50));
      });

      final future = aiService.generateText('Slow request', cancelToken: token);

      await Future.delayed(const Duration(milliseconds: 20));
      token.cancel();

      expect(() => future, throwsA(isA<OperationCancelledException>()));
    });
  });
}
