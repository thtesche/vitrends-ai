import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vitrends_ai/core/services/openai_chat_service.dart';

Future<List<String>> fetchModelsVia(MockClient client) => OpenAiChatService(
  baseUrl: 'https://api.example.com/v1',
  model: 'gpt-4o-mini',
  apiKey: 'test-key',
).fetchModels(httpClient: client);

void main() {
  group('OpenAiChatService.fetchModels', () {
    test('GETs /models with Bearer key and returns sorted model ids', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'data': [
              {'id': 'zephyr-7b'},
              {'id': 'llama-3.1-8b'},
              {'id': 'gpt-4o-mini'},
            ],
          }),
          200,
        );
      });

      final ids = await fetchModelsVia(client);

      expect(captured.method, 'GET');
      expect(captured.url.toString(), 'https://api.example.com/v1/models');
      expect(captured.headers['Authorization'], 'Bearer test-key');
      expect(ids, ['gpt-4o-mini', 'llama-3.1-8b', 'zephyr-7b']);
    });

    test('handles base url with trailing slash', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode({'data': []}), 200);
      });
      final service = OpenAiChatService(
        baseUrl: 'https://api.example.com/v1/',
        model: '',
        apiKey: 'k',
      );

      await expectLater(
        service.fetchModels(httpClient: client),
        throwsException,
      );
      expect(captured.url.toString(), 'https://api.example.com/v1/models');
    });

    test('throws descriptive error on 401 (insufficient key)', () async {
      final client = MockClient(
        (request) async => http.Response('unauthorized', 401),
      );

      expect(
        () => fetchModelsVia(client),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            allOf(contains('401'), contains('API-Key')),
          ),
        ),
      );
    });

    test('throws on 500 server error', () async {
      final client = MockClient((request) async => http.Response('boom', 500));

      expect(
        () => fetchModelsVia(client),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('HTTP 500'),
          ),
        ),
      );
    });

    test('throws on unexpected response format', () async {
      final client = MockClient(
        (request) async => http.Response('{"unexpected": true}', 200),
      );

      expect(() => fetchModelsVia(client), throwsA(isA<Exception>()));
    });

    test('throws when base url or key missing', () async {
      final client = MockClient((request) async => http.Response('', 200));

      expect(
        () => OpenAiChatService(
          baseUrl: '',
          model: '',
          apiKey: 'k',
        ).fetchModels(httpClient: client),
        throwsA(isA<Exception>()),
      );
      expect(
        () => OpenAiChatService(
          baseUrl: 'https://api.example.com/v1',
          model: '',
          apiKey: '',
        ).fetchModels(httpClient: client),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('OpenAiChatService failover', () {
    test('falls back to alternative URL on connection error', () async {
      final attempted = <String>[];
      final client = MockClient((request) async {
        attempted.add(request.url.host);
        if (request.url.host == 'dead.example.com') {
          throw http.ClientException('connection refused');
        }
        return http.Response(
          jsonEncode({
            'data': [
              {'id': 'local-model'},
            ],
          }),
          200,
        );
      });

      final ids = await OpenAiChatService(
        baseUrl: 'https://dead.example.com/v1',
        model: 'm',
        apiKey: 'k',
        fallbackBaseUrl: 'https://alive.example.com/v1',
      ).fetchModels(httpClient: client);

      expect(ids, ['local-model']);
      expect(attempted, ['dead.example.com', 'alive.example.com']);
    });

    test('retries both URLs and throws last connection error', () async {
      final attempted = <String>[];
      final client = MockClient((request) async {
        attempted.add(request.url.host);
        throw http.ClientException('unreachable');
      });

      await expectLater(
        () => OpenAiChatService(
          baseUrl: 'https://a.example.com/v1',
          model: 'm',
          apiKey: 'k',
          fallbackBaseUrl: 'https://b.example.com/v1',
        ).fetchModels(httpClient: client),
        throwsA(isA<http.ClientException>()),
      );
      expect(attempted, ['a.example.com', 'b.example.com']);
    });

    test('does not fail over on API errors (server answered)', () async {
      final attempted = <String>[];
      final client = MockClient((request) async {
        attempted.add(request.url.host);
        return http.Response('unauthorized', 401);
      });

      await expectLater(
        () => OpenAiChatService(
          baseUrl: 'https://a.example.com/v1',
          model: 'm',
          apiKey: 'k',
          fallbackBaseUrl: 'https://b.example.com/v1',
        ).fetchModels(httpClient: client),
        throwsA(isA<Exception>()),
      );
      expect(attempted, ['a.example.com']);
    });
  });
}
