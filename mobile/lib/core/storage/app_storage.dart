import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyToken     = 'auth_token';
  static const _keyUserId    = 'user_id';
  static const _keyUserType  = 'user_type'; // 'usuario' | 'paramedico'

  static Future<void> saveToken(String token) =>
      _storage.write(key: _keyToken, value: token);

  static Future<String?> getToken() =>
      _storage.read(key: _keyToken);

  static Future<void> saveUserId(int id) =>
      _storage.write(key: _keyUserId, value: id.toString());

  static Future<int?> getUserId() async {
    final v = await _storage.read(key: _keyUserId);
    return v != null ? int.tryParse(v) : null;
  }

  static Future<void> saveUserType(String type) =>
      _storage.write(key: _keyUserType, value: type);

  static Future<String?> getUserType() =>
      _storage.read(key: _keyUserType);

  static Future<void> clear() => _storage.deleteAll();

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
