import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cancel_token.dart';

/// Generic OpenAI-compatible chat completions client.
///
/// Works with any provider that implements `POST {baseUrl}/chat/completions`
/// with Bearer authentication (OpenAI, OpenRouter, LM Studio, vLLM, ...).
class OpenAiChatService {
  final String baseUrl;
  final String model;
  final String apiKey;
  final http.Client _client;

  OpenAiChatService({
    required this.baseUrl,
    required this.model,
    required this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  bool get isConfigured =>
      baseUrl.isNotEmpty && model.isNotEmpty && apiKey.isNotEmpty;

  /// Sends a chat completion request (non-streaming) and returns the
  /// assistant's text response.
  ///
  /// [messages] use the OpenAI shape: `{"role": ..., "content": ...}` where
  /// content is either a String or a list of content parts
  /// (`{"type": "text", "text": ...}` / `{"type": "image_url", ...}`).
  Future<String> chat({
    required List<Map<String, dynamic>> messages,
    String? responseMimeType,
    CancelToken? cancelToken,
  }) async {
    if (!isConfigured) {
      throw Exception('OpenAI-kompatibler Client ist nicht konfiguriert.');
    }

    if (cancelToken?.isCancelled ?? false) {
      throw OperationCancelledException();
    }

    final uri = _endpointUrl();
    final payload = <String, dynamic>{
      'model': model,
      'messages': messages,
      'stream': false,
    };
    if (responseMimeType != null) {
      payload['response_format'] = {'type': 'json_object'};
    }

    final request = http.Request('POST', uri)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Authorization'] = 'Bearer $apiKey'
      ..body = jsonEncode(payload);

    final stopwatch = Stopwatch()..start();
    try {
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 120));
      final response = await http.Response.fromStream(
        streamed,
      ).timeout(const Duration(seconds: 120));

      if (cancelToken?.isCancelled ?? false) {
        throw OperationCancelledException();
      }

      if (response.statusCode != 200) {
        throw Exception(
          'OpenAI API Fehler ${response.statusCode}: ${response.body}',
        );
      }

      final decoded = jsonDecode(response.body);
      final choices = decoded['choices'] as List<dynamic>?;
      if (choices == null || choices.isEmpty) {
        throw Exception('Keine Antwort vom Modell erhalten.');
      }
      final content = choices.first['message']?['content'] as String?;
      if (content == null || content.isEmpty) {
        throw Exception('Leere Antwort vom Modell.');
      }
      debugPrint(
        'OpenAiChatService: Antwort in ${stopwatch.elapsedMilliseconds}ms '
        'erhalten.',
      );
      return content;
    } on TimeoutException {
      throw Exception(
        'Zeitüberschreitung: Das Modell hat zu lange geantwortet.',
      );
    } finally {
      _closeOnCancel(cancelToken);
    }
  }

  void _closeOnCancel(CancelToken? cancelToken) {
    if (cancelToken?.isCancelled ?? false) {
      _client.close();
    }
  }

  /// Simple connectivity/auth check via a minimal chat request.
  Future<String> ping() async {
    final response = await chat(
      messages: const [
        {'role': 'user', 'content': 'Hi'},
      ],
    );
    return 'Verbindung OK! Antwort: $response';
  }

  Uri _endpointUrl() {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$normalized/chat/completions');
  }

  void dispose() => _client.close();
}
