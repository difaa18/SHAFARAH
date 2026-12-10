import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStore {
  static const _accessKey = 'shafarah_access_token';
  static const _refreshKey = 'shafarah_refresh_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> save({required String access, required String refresh}) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }
  Future<String?> access() => _storage.read(key: _accessKey);
  Future<String?> refresh() => _storage.read(key: _refreshKey);
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
