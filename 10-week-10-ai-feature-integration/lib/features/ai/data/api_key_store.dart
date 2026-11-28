import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// kontrak penyimpanan API key, fake dipakai di test.
abstract interface class ApiKeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> clear();
}

// key disimpan di keystore Android, tidak pernah di kode sumber.
class SecureApiKeyStore implements ApiKeyStore {
  const SecureApiKeyStore();

  static const _field = 'ai_api_key';
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _field);

  @override
  Future<void> write(String key) => _storage.write(key: _field, value: key);

  @override
  Future<void> clear() => _storage.delete(key: _field);
}
