import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'cancel_token.dart';

class OllamaService {
  static String? _cachedUrl;
  static Future<String?>? _discoveryFuture;

  /// Ermittelt die Basis-URL anhand der .env ODER durch einen Netzwerkscan.
  Future<String?> discoverOllamaUrl({String? manualUrl}) async {
    if (manualUrl != null && manualUrl.isNotEmpty) {
      debugPrint('Nutze manuelle Ollama URL: $manualUrl');
      return manualUrl;
    }

    if (_cachedUrl != null) {
      return _cachedUrl;
    }

    // Wenn bereits ein Scan läuft, hänge dich an diesen an
    if (_discoveryFuture != null) {
      debugPrint('Warte auf laufenden Netzwerk-Scan...');
      return _discoveryFuture;
    }

    _discoveryFuture = _performDiscovery();
    try {
      _cachedUrl = await _discoveryFuture;
      return _cachedUrl;
    } finally {
      _discoveryFuture = null;
    }
  }

  Future<String?> _performDiscovery() async {
    final envUrl = dotenv.env['OLLAMA_BASE_URL'];
    if (envUrl != null && envUrl.isNotEmpty) {
      debugPrint('Nutze Ollama Base URL aus .env: $envUrl');
      return envUrl;
    }

    debugPrint('Keine OLLAMA_BASE_URL in .env, starte Netzwerk-Scan...');
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );

      for (var interface in interfaces) {
        for (var address in interface.addresses) {
          if (address.isLoopback) continue;

          final ip = address.address;
          debugPrint('Scanne Subnetz von IP: $ip');

          final baseUrl = await _scanLocalSubnet(ip);
          if (baseUrl != null) {
            return baseUrl;
          }
        }
      }
    } catch (e) {
      debugPrint('Fehler beim Netzwerk-Scan: $e');
    }

    return null;
  }

  /// Scannt das C-Klasse Subnetz (1-254) nach Port 11434
  Future<String?> _scanLocalSubnet(String ip) async {
    final parts = ip.split('.');
    if (parts.length != 4) return null;

    final prefix = '${parts[0]}.${parts[1]}.${parts[2]}';
    debugPrint('Scanne Subnetz: $prefix.0/24');

    // Wir scannen in Batches, um das System nicht zu überlasten
    const batchSize = 32;
    for (var i = 1; i <= 254; i += batchSize) {
      final end = (i + batchSize < 255) ? i + batchSize : 255;
      final futures = <Future<String?>>[];

      for (var j = i; j < end; j++) {
        final targetIp = '$prefix.$j';
        futures.add(_testOllamaInstance(targetIp));
      }

      final results = await Future.wait(futures);
      for (var res in results) {
        if (res != null) return res;
      }
    }

    return null;
  }

  /// Prüft, ob auf targetIp:11434 Ollama läuft
  Future<String?> _testOllamaInstance(String targetIp) async {
    try {
      // Kurzer Socket-Check, ob der Port überhaupt offen ist
      final socket = await Socket.connect(
        targetIp,
        11434,
        timeout: const Duration(milliseconds: 500),
      );
      socket.destroy(); // Port ist offen!

      final url = 'http://$targetIp:11434';
      // Verifiziere per HTTP-Request
      final res = await http
          .get(Uri.parse('$url/api/tags')) // /api/tags ist sicherer als Root
          .timeout(const Duration(seconds: 2));

      if (res.statusCode == 200) {
        debugPrint('Ollama erfolgreich verifiziert auf: $url');
        return url;
      }
    } catch (e) {
      // Timeout oder Connection Refused -> keine Instanz hier
    }
    return null;
  }

  /// Wählt ein passendes Modell aus der Liste der verfügbaren Modelle.
  Future<String> _selectModel({bool hasImages = false}) async {
    final baseUrl = await discoverOllamaUrl();
    if (baseUrl == null) throw Exception('Ollama nicht erreichbar.');

    final tagsResponse = await http.get(Uri.parse('$baseUrl/api/tags'));
    if (tagsResponse.statusCode != 200) {
      throw Exception('Fehler beim Abfragen der Modelle');
    }

    final tagsJson = jsonDecode(tagsResponse.body);
    final models = tagsJson['models'] as List<dynamic>?;

    if (models == null || models.isEmpty) {
      throw Exception('Keine Modelle in Ollama installiert.');
    }

    String? selectedModel;
    if (hasImages) {
      final visionModel = models.firstWhere(
        (m) =>
            (m['name'] as String).contains('llava') ||
            (m['name'] as String).contains('moondream') ||
            (m['name'] as String).contains('bakllava') ||
            (m['name'] as String).contains('gemma'),
        orElse: () => null,
      );
      selectedModel = visionModel?['name'];
    }

    // Fallback oder Standard-Textmodell (Gemma bevorzugt)
    if (selectedModel == null) {
      final gemmaModel = models.firstWhere(
        (m) => (m['name'] as String).contains('gemma'),
        orElse: () => null,
      );
      selectedModel = gemmaModel?['name'] ?? models[0]['name'];
    }

    return selectedModel!;
  }

  /// Nutzt den /api/chat Endpoint für strukturierte Konversationen.
  Future<(String, Duration?)> chat({
    required List<Map<String, dynamic>> messages,
    Map<String, dynamic>? options,
    String? manualUrl,
    CancelToken? cancelToken,
    void Function(String)? onThinking,
  }) async {
    final baseUrl = await discoverOllamaUrl(manualUrl: manualUrl);
    if (baseUrl == null) {
      throw Exception('Ollama nicht erreichbar.');
    }

    if (cancelToken?.isCancelled ?? false) {
      throw OperationCancelledException();
    }

    // Prüfen, ob Bilder in den Nachrichten sind
    final hasImages = messages.any(
      (m) => m['images'] != null && (m['images'] as List).isNotEmpty,
    );
    final modelName = await _selectModel(hasImages: hasImages);

    final chatUrl = Uri.parse('$baseUrl/api/chat');
    final payload = <String, dynamic>{
      "model": modelName,
      "messages": messages,
      "stream": true,
      if (options != null) "options": options,
    };

    final client = http.Client();
    final request = http.StreamedRequest('POST', chatUrl);
    request.headers['Content-Type'] = 'application/json';
    request.sink.add(utf8.encode(jsonEncode(payload)));
    request.sink.close();

    cancelToken?.onCancel = () {
      debugPrint('Ollama Chat-Anfrage wird abgebrochen...');
      client.close();
    };

    try {
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 120)); // Erhöht auf 120 Sekunden

      if (response.statusCode != 200) {
        throw Exception('Ollama API Fehler: ${response.statusCode}');
      }

      final completeResponse = StringBuffer();
      final thinkingBuffer = StringBuffer();
      bool isThinking = false;
      Duration? totalDuration;

      await for (final line
          in response.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        if (cancelToken?.isCancelled ?? false) {
          throw OperationCancelledException();
        }

        if (line.trim().isEmpty) continue;

        try {
          final chunk = jsonDecode(line);
          final message = chunk['message'] as Map<String, dynamic>?;

          // 1. Check for official 'thinking' field
          final officialThinking = message?['thinking'] as String?;
          if (officialThinking != null && officialThinking.isNotEmpty) {
            thinkingBuffer.write(officialThinking);
            onThinking?.call(thinkingBuffer.toString());
          }

          // 2. Check for content and handle manual <think> tags fallback
          final text = message?['content'] as String?;
          if (text != null) {
            String remainingText = text;

            // Simple state machine to catch <think> and </think> tags
            if (!isThinking && remainingText.contains('<think>')) {
              isThinking = true;
              final parts = remainingText.split('<think>');
              if (parts[0].isNotEmpty) completeResponse.write(parts[0]);
              remainingText = parts.length > 1 ? parts[1] : '';
            }

            if (isThinking && remainingText.contains('</think>')) {
              isThinking = false;
              final parts = remainingText.split('</think>');
              thinkingBuffer.write(parts[0]);
              onThinking?.call(thinkingBuffer.toString());
              remainingText = parts.length > 1 ? parts[1] : '';
            }

            if (isThinking) {
              thinkingBuffer.write(remainingText);
              onThinking?.call(thinkingBuffer.toString());
            } else {
              completeResponse.write(remainingText);
            }
          }

          // 3. Extract total_duration from final chunk (nanos)
          if (chunk['done'] == true) {
            final nanos = chunk['total_duration'] as int?;
            if (nanos != null) {
              totalDuration = Duration(microseconds: nanos ~/ 1000);
            }
            break;
          }
        } catch (e) {
          debugPrint(
            'Fehler beim Parsen des Ollama-Chat-Chunks: $e\nLine: $line',
          );
        }
      }

      return (completeResponse.toString(), totalDuration);
    } on TimeoutException catch (_) {
      debugPrint('Ollama Timeout nach 120 Sekunden erreicht.');
      throw Exception(
        'Ollama Timeout: Das Modell hat zu lange zum Antworten gebraucht.',
      );
    } on http.ClientException catch (e) {
      if (cancelToken?.isCancelled ?? false) {
        throw OperationCancelledException();
      }
      debugPrint('Ollama ClientException: $e');
      rethrow;
    } finally {
      client.close();
    }
  }

  /// Generiert eine Antwort basierend auf einem Prompt und optionalen Bildern (Base64).
  /// Veraltet: bitte stattdessen [chat] nutzen.
  Future<String> generate({
    required String prompt,
    List<String>? imagesBase64,
    String? manualUrl,
    CancelToken? cancelToken,
  }) async {
    // Wir leiten jetzt intern auf chat um, um den Code zu vereinheitlichen
    final (content, _) = await chat(
      messages: [
        {
          "role": "user",
          "content": prompt,
          if (imagesBase64 != null) "images": imagesBase64,
        },
      ],
      manualUrl: manualUrl,
      cancelToken: cancelToken,
    );
    return content;
  }

  /// Führt einen einfachen HTTP-Ping (Generierung) durch
  Future<String> pingOllama({String? manualUrl}) async {
    try {
      final responseText = await generate(
        prompt: "Hallo",
        manualUrl: manualUrl,
      );
      return 'Erfolg! Antwort: $responseText';
    } catch (e) {
      rethrow;
    }
  }
}
