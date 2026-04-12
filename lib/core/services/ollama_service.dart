import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class OllamaService {
  /// Ermittelt die Basis-URL anhand der .env ODER durch einen Netzwerkscan.
  Future<String?> discoverOllamaUrl({String? manualUrl}) async {
    if (manualUrl != null && manualUrl.isNotEmpty) {
      debugPrint('Nutze manuelle Ollama URL: $manualUrl');
      return manualUrl;
    }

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

  /// Führt einen einfachen HTTP-Ping (Generierung) durch
  Future<String> pingOllama({String? manualUrl}) async {
    final baseUrl = await discoverOllamaUrl(manualUrl: manualUrl);

    if (baseUrl == null) {
      throw Exception(
        'Keine Ollama Instanz im Netzwerk gefunden und OLLAMA_BASE_URL nicht gesetzt.',
      );
    }

    // 1. Installierte Modelle abfragen
    final tagsUrl = Uri.parse('$baseUrl/api/tags');
    debugPrint('Frage Modelle ab: $tagsUrl');

    final tagsResponse = await http
        .get(tagsUrl)
        .timeout(const Duration(seconds: 3));
    if (tagsResponse.statusCode != 200) {
      throw Exception(
        'Fehler beim Abfragen der Modelle: ${tagsResponse.statusCode}',
      );
    }

    final tagsJson = jsonDecode(tagsResponse.body);
    final models = tagsJson['models'] as List<dynamic>?;

    if (models == null || models.isEmpty) {
      throw Exception(
        'Ollama Instanz erreichbar, aber es sind keine Modelle installiert.',
      );
    }

    final modelName = models[0]['name'] as String;
    debugPrint('Nutze Ollama-Modell: $modelName');

    // 2. Ping Senden ('Hallo')
    final generateUrl = Uri.parse('$baseUrl/api/generate');
    final payload = {"model": modelName, "prompt": "Hallo", "stream": false};

    debugPrint('Sende Ping an Ollama: $payload');
    final start = DateTime.now();

    final generateResponse = await http
        .post(
          generateUrl,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));

    final duration = DateTime.now().difference(start).inMilliseconds;

    if (generateResponse.statusCode == 200) {
      final resJson = jsonDecode(generateResponse.body);
      final responseText = resJson['response'] ?? '';
      return 'Erfolg! Modell: $modelName\nAntwort: $responseText\nDauer: $duration ms';
    } else {
      throw Exception(
        'Ollama API Fehler: ${generateResponse.statusCode}\nResponse: ${generateResponse.body}',
      );
    }
  }
}
