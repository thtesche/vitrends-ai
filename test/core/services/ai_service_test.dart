import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/core/services/ai_service.dart';
import 'package:vitrends_ai/core/services/openai_chat_service.dart';
import 'package:vitrends_ai/core/services/cancel_token.dart';
import 'package:mocktail/mocktail.dart';

class MockOpenAiChatService extends Mock implements OpenAiChatService {}

void main() {
  late AiService aiService;
  late MockOpenAiChatService mockOpenai;

  setUpAll(() {
    registerFallbackValue(CancelToken());
  });

  setUp(() {
    mockOpenai = MockOpenAiChatService();
    when(() => mockOpenai.isConfigured).thenReturn(true);
  });

  group('AiService Tests', () {
    test('generateText uses OpenAI-compatible client', () async {
      aiService = AiService(openaiService: mockOpenai);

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
    });

    test('generateText throws clear error when not configured', () async {
      aiService = AiService();

      expect(
        () => aiService.generateText('Hello'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('OpenAI-kompatibler Anbieter'),
          ),
        ),
      );
    });

    test('Cancellation token stops request', () async {
      aiService = AiService(openaiService: mockOpenai);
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
