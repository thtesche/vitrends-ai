import 'package:vitrends_ai/core/services/gemini_service.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/core/services/ai_service.dart';
import 'package:vitrends_ai/core/services/openai_chat_service.dart';
import 'package:vitrends_ai/core/services/cancel_token.dart';
import 'package:mocktail/mocktail.dart';

class MockOpenAiChatService extends Mock implements OpenAiChatService {}

class MockGeminiService extends Mock implements GeminiService {}

void main() {
  late AiService aiService;
  late MockOpenAiChatService mockOpenai;
  late MockGeminiService mockGemini;

  setUpAll(() async {
    registerFallbackValue(CancelToken());
    registerFallbackValue(GenerationConfig());
  });

  setUp(() {
    mockOpenai = MockOpenAiChatService();
    mockGemini = MockGeminiService();
  });

  group('AiService Tests', () {
    test(
      'generateText uses OpenAI-compatible client when configured',
      () async {
        aiService = AiService(
          openaiService: mockOpenai,
          geminiService: mockGemini,
          apiKey: 'test_key',
          modelName: 'test_model',
        );

        when(
          () => mockOpenai.chat(
            messages: any(named: 'messages'),
            responseMimeType: any(named: 'responseMimeType'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) async => 'OpenAI Response');

        final response = await aiService.generateText('Hello');

        expect(response, 'OpenAI Response');
        verify(
          () => mockOpenai.chat(
            messages: any(named: 'messages'),
            responseMimeType: any(named: 'responseMimeType'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).called(1);
      },
    );

    test('generateText falls back to Gemini if OpenAI client fails', () async {
      aiService = AiService(
        openaiService: mockOpenai,
        geminiService: mockGemini,
        apiKey: 'test_key',
        modelName: 'test_model',
      );

      when(
        () => mockOpenai.chat(
          messages: any(named: 'messages'),
          responseMimeType: any(named: 'responseMimeType'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenThrow(Exception('OpenAI connection failed'));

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
        () => mockOpenai.chat(
          messages: any(named: 'messages'),
          responseMimeType: any(named: 'responseMimeType'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);

      expect(response, 'Gemini Response');
    });

    test('Cancellation token stops request', () async {
      aiService = AiService(
        openaiService: mockOpenai,
        geminiService: mockGemini,
        apiKey: 'test_key',
        modelName: 'test_model',
      );
      final token = CancelToken();

      when(
        () => mockOpenai.chat(
          messages: any(named: 'messages'),
          responseMimeType: any(named: 'responseMimeType'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async {
        // Use a loop to check for cancellation manually in the mock
        for (int i = 0; i < 20; i++) {
          await Future.delayed(const Duration(milliseconds: 10));
          if (token.isCancelled) throw OperationCancelledException();
        }
        return 'Done';
      });

      final future = aiService.generateText('Slow request', cancelToken: token);

      await Future.delayed(const Duration(milliseconds: 20));
      token.cancel();

      expect(() => future, throwsA(isA<OperationCancelledException>()));
    });
  });
}
