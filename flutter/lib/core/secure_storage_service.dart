import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for accessing secure storage
class SecureStorageService {
  static const _storage = FlutterSecureStorage();
  // Key under which is token stored
  static const _keyToken = 'bearer_token';

  /// Updates token value in storate to provided [token]
  static Future<void> setToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  /// Returns token from secure storage
  static Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  /// Deletes token from secure storage
  static Future<void> deleteToken() async {
    await _storage.delete(key: _keyToken);
  }}