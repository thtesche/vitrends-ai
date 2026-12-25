import 'package:flutter/services.dart';

/// Opens the Health Connect permissions screen for this app (Android only).
///
/// The in-app Health Connect plugin cannot navigate there, so this goes
/// through a small platform channel in MainActivity. Returns a short string
/// describing which screen was opened, or null on unsupported platforms.
class HealthSettingsService {
  static const MethodChannel _channel = MethodChannel(
    'vitrends_ai/health_settings',
  );

  static Future<String?> openHealthConnectSettings() async {
    try {
      return await _channel.invokeMethod<String>('openHealthConnectSettings');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
