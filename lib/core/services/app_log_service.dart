import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Ein leichter, persistentes Datei-Logging für den Release-Build.
///
/// Release-Apps schreiben keine Logcat-/debugPrint-Ausgaben mehr, fehlgeschlagene
/// Scans waren dadurch nicht mehr nachvollziehbar. Diese Services schreibt:
///  * [AppLogService.appLogFileName]: alle Fehler/Ereignisse als Textzeilen
///  * [AppLogService.scanErrorLogFileName]: Foodscanner-Fehler als JSON-Zeilen
///    mit Stage, Bildpfad und Stacktrace (ein Eintrag pro fehlgeschlagenem Scan)
///
/// Export: Über die Einstellungen ("Logs exportieren") oder per adb:
///   adb shell run-as de.health.vitrends_ai cat /data/data/&lt;pkg&gt;/files/logs/app.log
class AppLogService {
  AppLogService._();

  static final AppLogService instance = AppLogService._();

  static const appLogFileName = 'app.log';
  static const scanErrorLogFileName = 'scan_errors.jsonl';

  /// Rotate, sobald eine Datei größer als diese Größe ist (max. 3 Rotationen).
  static const _maxLogBytes = 512 * 1024;

  Future<Directory>? _logsDir;

  Future<Directory> logsDirectory() {
    return _logsDir ??= (() async {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(appDir.path, 'logs'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    })();
  }

  Future<File> _file(String name) async {
    final dir = await logsDirectory();
    final file = File(p.join(dir.path, name));
    // Rotation: alte Datei anhängen, neue starting.
    if (await file.exists() && await file.length() > _maxLogBytes) {
      await file.rename(p.join(dir.path, '$name.1'));
    }
    return file;
  }

  Future<void> _append(String name, String line) async {
    try {
      final file = await _file(name);
      await file.writeAsString('$line\n', mode: FileMode.append);
    } catch (e, st) {
      // Logging darf nie die App mitreißen.
      debugPrint('AppLogService: write failed: $e\n$st');
    }
  }

  String _ts() => DateTime.now().toIso8601String();

  void info(String scope, String message) {
    _append(appLogFileName, '[${_ts()}] INFO  [$scope] $message');
  }

  void warning(String scope, String message) {
    _append(appLogFileName, '[${_ts()}] WARN  [$scope] $message');
  }

  void error(String scope, Object error, [StackTrace? stack]) {
    _append(appLogFileName, '[${_ts()}] ERROR [$scope] $error');
    if (stack != null) {
      _append(appLogFileName, stack.toString().replaceAll('\n', '\n    '));
    }
  }

  /// Strukturierter Eintrag pro fehlgeschlagenem Foodscan (JSON-Zeile).
  Future<void> recordScanFailure({
    required String stage,
    String? imagePath,
    required Object error,
    StackTrace? stack,
    Map<String, Object?>? details,
  }) {
    final entry = jsonEncode({
      'timestamp': _ts(),
      'stage': stage,
      'imagePath': imagePath,
      'error': error.toString(),
      'stack': stack?.toString(),
      ...?details,
    });
    return _append(scanErrorLogFileName, entry);
  }

  /// Global uncaught Flutter-/Dart-Fehler abfangen (in main() registrieren).
  void registerGlobalErrorHandlers() {
    FlutterError.onError = (details) {
      error('FlutterError', details.exception, details.stack);
    };
    PlatformDispatcher.instance.onError = (e, stack) {
      error('PlatformDispatcher', e, stack);
      return true; // Verhindert sofortigen Prozessabbruch.
    };
  }

  /// Alle Log-Dateien für den Export einsammeln (Text, zusammengeführt).
  Future<String> collectForExport() async {
    final buffer = StringBuffer();
    try {
      final dir = await logsDirectory();
      final files = await dir
          .list()
          .where((f) => f is File)
          .cast<File>()
          .toList();
      files.sort((a, b) => a.path.compareTo(b.path));
      for (final f in files) {
        buffer.writeln('===== ${p.basename(f.path)} =====');
        buffer.writeln(await f.readAsString());
      }
    } catch (e) {
      buffer.writeln('(log collection failed: $e)');
    }
    return buffer.toString();
  }

  Future<void> clear() async {
    try {
      final dir = await logsDirectory();
      await for (final f in dir.list()) {
        if (f is File) {
          await f.delete();
        }
      }
    } catch (_) {}
  }
}
