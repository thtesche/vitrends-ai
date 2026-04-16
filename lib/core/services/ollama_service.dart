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

  /// Determines the base URL from .env OR through a network scan.
  Future<String?> discoverOllamaUrl({String? manualUrl}) async {
    if (manualUrl != null && manualUrl.isNotEmpty) {
      debugPrint('Using manual Ollama URL: $manualUrl');
      return manualUrl;
    }

    if (_cachedUrl != null) {
      return _cachedUrl;
    }

    // If a scan is already running, attach to it
    if (_discoveryFuture != null) {
      debugPrint('Waiting for current network scan...');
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
      debugPrint('Error during network scan: $e');
    }

    return null;
  }

  /// Scans the C-Class subnet (1-254) for port 11434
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

  /// Checks if Ollama is running on targetIp:11434
  Future<String?> _testOllamaInstance(String targetIp) async {
    try {
      // Quick socket check to see if the port is even open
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
      // Timeout or Connection Refused -> no instance here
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
      throw Exception('No models installed in Ollama.');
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

    // Fallback or default text model (Gemma preferred)
    if (selectedModel == null) {
      final gemmaModel = models.firstWhere(
        (m) => (m['name'] as String).contains('gemma'),
        orElse: () => null,
      );
      selectedModel = gemmaModel?['name'] ?? models[0]['name'];
    }

    return selectedModel!;
  }

  /// Uses the /api/chat endpoint for structured conversations.
  Future<(String, Duration?)> chat({
    required List<Map<String, dynamic>> messages,
    Map<String, dynamic>? options,
    String? manualUrl,
    CancelToken? cancelToken,
    void Function(String)? onThinking,
  }) async {
    final baseUrl = await discoverOllamaUrl(manualUrl: manualUrl);
    if (baseUrl == null) {
      throw Exception('Ollama unreachable.');
    }

    if (cancelToken?.isCancelled ?? false) {
      throw OperationCancelledException();
    }

    // Check if there are images in the messages
    final hasImages = messages.any(
      (m) => m['images'] != null && (m['images'] as List).isNotEmpty,
    );
    final modelName = await _selectModel(hasImages: hasImages);

    final chatUrl = Uri.parse('$baseUrl/api/chat');
    final payload = <String, dynamic>{
      "model": modelName,
      "messages": messages,
      "stream": true,
      "options": ?options,
    };

    final client = http.Client();
    final request = http.StreamedRequest('POST', chatUrl);
    request.headers['Content-Type'] = 'application/json';
    request.sink.add(utf8.encode(jsonEncode(payload)));
    request.sink.close();

    cancelToken?.onCancel = () {
      debugPrint('Ollama chat request being cancelled...');
      client.close();
    };

    try {
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 120)); // Increased to 120 seconds

      if (response.statusCode != 200) {
        throw Exception('Ollama API error: ${response.statusCode}');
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
          debugPrint('Error parsing Ollama chat chunk: $e\nLine: $line');
        }
      }

      return (completeResponse.toString(), totalDuration);
    } on TimeoutException catch (_) {
      debugPrint('Ollama timeout after 120 seconds reached.');
      throw Exception('Ollama timeout: The model took too long to respond.');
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

  /// Generates a response based on a prompt and optional images (Base64).
  /// Deprecated: please use [chat] instead.
  Future<String> generate({
    required String prompt,
    List<String>? imagesBase64,
    String? manualUrl,
    CancelToken? cancelToken,
  }) async {
    // We now internally redirect to chat for code unification
    final (content, _) = await chat(
      messages: [
        {"role": "user", "content": prompt, "images": ?imagesBase64},
      ],
      manualUrl: manualUrl,
      cancelToken: cancelToken,
    );
    return content;
  }

  /// Performs a simple HTTP ping (generation)
  Future<String> pingOllama({String? manualUrl}) async {
    try {
      final responseText = await generate(
        prompt: "Hallo",
        manualUrl: manualUrl,
      );
      return 'Success! Response: $responseText';
    } catch (e) {
      rethrow;
    }
  }
}
