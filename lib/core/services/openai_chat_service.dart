import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cancel_token.dart';
import 'app_log_service.dart';

/// Generic OpenAI-compatible chat completions client.
///
/// Works with any provider that implements `POST {baseUrl}/chat/completions`
/// with Bearer authentication (OpenAI, OpenRouter, LM Studio, vLLM, ...).
///
/// When [fallbackBaseUrl] is set (e.g. LAN-URL <-> Tailscale-URL), requests
/// automatically fail over on connection errors. The last reachable URL is
/// remembered briefly to skip dead candidates on subsequent requests.
class OpenAiChatService {
  final String baseUrl;
  final String model;
  final String apiKey;

  /// Alternative URL tried when [baseUrl] is unreachable.
  final String? fallbackBaseUrl;

  /// Remembers which URL worked last, so a known-dead candidate is skipped
  /// for [_preferredUrlTtl].
  String? _lastReachableUrl;
  DateTime? _lastReachableAt;

  static const _preferredUrlTtl = Duration(minutes: 5);

  OpenAiChatService({
    required this.baseUrl,
    required this.model,
    required this.apiKey,
    this.fallbackBaseUrl,
  });

  bool get isConfigured =>
      baseUrl.isNotEmpty && model.isNotEmpty && apiKey.isNotEmpty;

  /// Candidate URLs ordered by likelihood: last reachable one first, then
  /// primary, then fallback (deduplicated, empties dropped).
  List<String> get _candidateUrls {
    final urls = <String>[
      if (_lastReachableUrl != null &&
          _lastReachableAt != null &&
          DateTime.now().difference(_lastReachableAt!) < _preferredUrlTtl)
        _lastReachableUrl!,
      baseUrl,
      if (fallbackBaseUrl != null && fallbackBaseUrl!.isNotEmpty)
        fallbackBaseUrl!,
    ];
    return urls.toSet().toList();
  }

  bool _isConnectionError(Object error) =>
      error is SocketException ||
      error is TimeoutException ||
      error is http.ClientException;

  void _markReachable(String url) {
    _lastReachableUrl = url;
    _lastReachableAt = DateTime.now();
  }

  /// Runs [action] against each candidate URL; on connection errors tries the
  /// next one. Server/API errors (e.g. 4xx/5xx) are not retried on another
  /// URL because the server answered fine.
  Future<T> _withFailover<T>(Future<T> Function(String baseUrl) action) async {
    final candidates = _candidateUrls;
    Object? lastError;
    for (final url in candidates) {
      try {
        final result = await action(url);
        _markReachable(url);
        return result;
      } on Object catch (e) {
        if (!_isConnectionError(e)) rethrow;
        lastError = e;
        AppLogService.instance.warning(
          'OpenAiChatService',
          '$url nicht erreichbar (${e.runtimeType}: $e) – '
              'nächsten Kandidaten versuchen.',
        );
        debugPrint(
          'OpenAiChatService: $url nicht erreichbar '
          '(${e.runtimeType}), nächste Kandidaten versuchen.',
        );
      }
    }
    throw lastError ?? Exception('Keine Server-URL erreichbar.');
  }

  String _join(String baseUrl, String path) {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$normalized$path';
  }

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

    final payload = <String, dynamic>{
      'model': model,
      'messages': messages,
      'stream': false,
    };
    if (responseMimeType != null) {
      payload['response_format'] = {'type': 'json_object'};
    }
    final body = jsonEncode(payload);

    final stopwatch = Stopwatch()..start();
    return _withFailover((url) async {
      // Eigener Client pro Request: ein Cancel darf keine geteilte Verbindung
      // schließen und damit parallel laufende Requests abbrechen.
      final client = http.Client();
      try {
        final request =
            http.Request('POST', Uri.parse(_join(url, '/chat/completions')))
              ..headers['Content-Type'] = 'application/json'
              ..headers['Authorization'] = 'Bearer $apiKey'
              ..body = body;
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
          'OpenAiChatService: Antwort von $url in '
          '${stopwatch.elapsedMilliseconds}ms erhalten.',
        );
        return content;
      } on TimeoutException {
        AppLogService.instance.warning(
          'OpenAiChatService',
          'Timeout nach 120s – Modell hat nicht geantwortet.',
        );
        throw Exception(
          'Zeitüberschreitung: Das Modell hat zu lange geantwortet.',
        );
      } finally {
        client.close();
      }
    });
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

    return _withFailover((url) async {
      final client = httpClient ?? http.Client();
      try {
        final streamed = await client
            .send(
              http.Request('GET', Uri.parse(_join(url, '/models')))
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
    });
  }

  /// Kein Ressourcen-Leak mehr (Client pro Request), bleibt der API wegen
  /// [ref.onDispose] in ai_provider.dart erhalten.
  void dispose() {}
}
