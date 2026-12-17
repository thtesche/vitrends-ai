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

  OpenAiChatService({
    required this.baseUrl,
    required this.model,
    required this.apiKey,
  });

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
    // Eigener Client pro Request: ein Cancel darf keine geteilte Verbindung
    // schließen und damit parallel laufende Requests abbrechen.
    final client = http.Client();
    try {
      final streamed = await client
          .send(request)
          .timeout(const Duration(seconds: 120));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 120));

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
      client.close();
    }
  }

  /// Loads the list of available model IDs via `GET {baseUrl}/models`
  /// (OpenAI-compatible list endpoint) using the Bearer key.
  ///
  /// Throws a descriptive [Exception] when the server cannot be reached,
  /// the key is insufficient or the response is malformed.
  ///
  /// [httpClient] can be injected for tests; otherwise a client is created
  /// and closed per call.
  Future<List<String>> fetchModels({
    http.Client? httpClient,
    CancelToken? cancelToken,
  }) async {
    if (baseUrl.isEmpty) {
      throw Exception('Keine Base-URL konfiguriert.');
    }
    if (apiKey.isEmpty) {
      throw Exception('Kein API-Key konfiguriert.');
    }

    final client = httpClient ?? http.Client();
    try {
      final streamed = await client
          .send(
            http.Request('GET', _modelsUrl())
              ..headers['Authorization'] = 'Bearer $apiKey',
          )
          .timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 30));

      if (cancelToken?.isCancelled ?? false) {
        throw OperationCancelledException();
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception(
          'Zugriff verweigert (HTTP ${response.statusCode}): '
          'API-Key fehlt oder ist unzureichend.',
        );
      }
      if (response.statusCode != 200) {
        throw Exception(
          'Modell-Liste nicht verfügbar (HTTP ${response.statusCode}): '
          '${response.body}',
        );
      }

      final decoded = jsonDecode(response.body);
      final data = decoded is Map ? decoded['data'] : null;
      if (data is! List) {
        throw Exception('Unerwartetes Antwortformat von /models.');
      }
      final ids = <String>[];
      for (final entry in data) {
        if (entry is Map) {
          final id = entry['id'];
          if (id is String && id.isNotEmpty) ids.add(id);
        }
      }
      if (ids.isEmpty) {
        throw Exception('Server hat keine Modelle zurückgegeben.');
      }
      ids.sort();
      return ids;
    } on TimeoutException {
      throw Exception('Zeitüberschreitung: Server antwortet nicht.');
    } finally {
      if (httpClient == null) {
        client.close();
      }
    }
  }

  Uri _modelsUrl() {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$normalized/models');
  }

  Uri _endpointUrl() {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$normalized/chat/completions');
  }

  /// Kein Ressourcen-Leak mehr (Client pro Request), bleibt der API wegen
  /// [ref.onDispose] in ai_provider.dart erhalten.
  void dispose() {}
}
