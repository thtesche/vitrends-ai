import 'dart:convert';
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

  /// Generiert eine Antwort basierend auf einem Prompt und optionalen Bildern (Base64).
  /// Nutzt HTTP-Streaming für bessere Abbrechbarkeit.
  Future<String> generate({
    required String prompt,
    List<String>? imagesBase64,
    String? manualUrl,
    CancelToken? cancelToken,
  }) async {
    final baseUrl = await discoverOllamaUrl(manualUrl: manualUrl);
    if (baseUrl == null) {
      throw Exception('Ollama nicht erreichbar.');
    }

    if (cancelToken?.isCancelled ?? false) {
      throw OperationCancelledException();
    }

    // 1. Modelle abfragen
    final tagsResponse = await http.get(Uri.parse('$baseUrl/api/tags'));
    if (tagsResponse.statusCode != 200) {
      throw Exception('Fehler beim Abfragen der Modelle');
    }

    final tagsJson = jsonDecode(tagsResponse.body);
    final models = tagsJson['models'] as List<dynamic>?;

    if (models == null || models.isEmpty) {
      throw Exception('Keine Modelle in Ollama installiert.');
    }

    // 2. Modell auswählen
    String modelName = models[0]['name'] as String;

    final hasImages = imagesBase64 != null && imagesBase64.isNotEmpty;

    if (hasImages) {
      final visionModel = models.firstWhere(
        (m) =>
            (m['name'] as String).contains('llava') ||
            (m['name'] as String).contains('moondream') ||
            (m['name'] as String).contains('gemma'),
        orElse: () => null,
      );
      if (visionModel != null) {
        modelName = visionModel['name'];
        debugPrint(
          'Nutze Vision-kompatibles Modell für Bildanalyse: $modelName',
        );
      }
    } else {
      final gemmaModel = models.firstWhere(
        (m) => (m['name'] as String).contains('gemma'),
        orElse: () => null,
      );
      if (gemmaModel != null) {
        modelName = gemmaModel['name'];
        debugPrint('Nutze Gemma-Modell für Text: $modelName');
      }
    }

    final generateUrl = Uri.parse('$baseUrl/api/generate');
    final payload = {
      "model": modelName,
      "prompt": prompt,
      "stream": true, // Aktiviert Streaming
      if (imagesBase64 != null && imagesBase64.isNotEmpty)
        "images": imagesBase64,
    };

    final client = http.Client();
    final request = http.StreamedRequest('POST', generateUrl);
    request.headers['Content-Type'] = 'application/json';
    request.sink.add(utf8.encode(jsonEncode(payload)));
    request.sink.close();

    cancelToken?.onCancel = () {
      debugPrint('Ollama Anfrage wird abgebrochen...');
      client.close();
    };

    try {
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 45));

      if (response.statusCode != 200) {
        throw Exception('Ollama API Fehler: ${response.statusCode}');
      }

      final completeResponse = StringBuffer();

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
          final text = chunk['response'] as String?;
          if (text != null) {
            completeResponse.write(text);
          }
          if (chunk['done'] == true) {
            break;
          }
        } catch (e) {
          debugPrint('Fehler beim Parsen des Ollama-Chunks: $e\nLine: $line');
        }
      }

      return completeResponse.toString();
    } on http.ClientException catch (_) {
      if (cancelToken?.isCancelled ?? false) {
        throw OperationCancelledException();
      }
      rethrow;
    } finally {
      client.close();
    }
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
