import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyToken  = 'auth_token';
  static const _keyUserId = 'user_id';
  static const _keyRol    = 'user_rol';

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

  static Future<void> saveRol(String rol) =>
      _storage.write(key: _keyRol, value: rol);

  static Future<String?> getRol() => _storage.read(key: _keyRol);

  static Future<void> clear() => _storage.deleteAll();

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
