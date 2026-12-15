import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction over platform secure storage (Keychain / Keystore) so the
/// settings layer stays testable without platform plugins.
abstract class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Real implementation backed by flutter_secure_storage.
class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  final FlutterSecureStorage _storage;

  FlutterSecureKeyValueStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// In-memory implementation for tests / when no platform storage exists.
class InMemorySecureStore implements SecureKeyValueStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

/// Reads a secret, falling back to null if the platform store is
/// unavailable (e.g. in tests without plugin mocking).
Future<String?> readSecretOrNull(SecureKeyValueStore store, String key) async {
  try {
    return await store.read(key);
  } catch (e) {
    debugPrint('Secure store nicht verfügbar ($key): $e');
    return null;
  }
}
