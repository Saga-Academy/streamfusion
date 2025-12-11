import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Auth tokens
  static const String _authTokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _obsTokenKey = 'obs_websocket_token';
  static const String _obsHostKey = 'obs_websocket_host';
  static const String _obsPortKey = 'obs_websocket_port';

  // User preferences
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';

  // Auth methods
  Future<void> storeAuthToken(String token) async {
    await _storage.write(key: _authTokenKey, value: token);
  }

  Future<String?> getAuthToken() async {
    return await _storage.read(key: _authTokenKey);
  }

  Future<void> storeRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  Future<void> clearAuthTokens() async {
    await _storage.delete(key: _authTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  // OBS WebSocket methods
  Future<void> storeOBSToken(String token) async {
    await _storage.write(key: _obsTokenKey, value: token);
  }

  Future<String?> getOBSToken() async {
    return await _storage.read(key: _obsTokenKey);
  }

  Future<void> storeOBSHost(String host) async {
    await _storage.write(key: _obsHostKey, value: host);
  }

  Future<String?> getOBSHost() async {
    return await _storage.read(key: _obsHostKey);
  }

  Future<void> storeOBSPort(String port) async {
    await _storage.write(key: _obsPortKey, value: port);
  }

  Future<String?> getOBSPort() async {
    return await _storage.read(key: _obsPortKey);
  }

  Future<void> clearOBSCredentials() async {
    await _storage.delete(key: _obsTokenKey);
    await _storage.delete(key: _obsHostKey);
    await _storage.delete(key: _obsPortKey);
  }

  // User methods
  Future<void> storeUserInfo({
    required String userId,
    required String email,
    required String name,
  }) async {
    await Future.wait([
      _storage.write(key: _userIdKey, value: userId),
      _storage.write(key: _userEmailKey, value: email),
      _storage.write(key: _userNameKey, value: name),
    ]);
  }

  Future<Map<String, String?>> getUserInfo() async {
    final results = await Future.wait([
      _storage.read(key: _userIdKey),
      _storage.read(key: _userEmailKey),
      _storage.read(key: _userNameKey),
    ]);

    return {
      'userId': results[0],
      'email': results[1],
      'name': results[2],
    };
  }

  Future<void> clearUserInfo() async {
    await Future.wait([
      _storage.delete(key: _userIdKey),
      _storage.delete(key: _userEmailKey),
      _storage.delete(key: _userNameKey),
    ]);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getAuthToken();
    return token != null && token.isNotEmpty;
  }
}