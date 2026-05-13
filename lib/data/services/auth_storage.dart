import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/models/auth_tokens.dart';

class AuthStorage {
  AuthStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const _accessKey = 'notei.access_token';
  static const _refreshKey = 'notei.refresh_token';
  static const _typeKey = 'notei.token_type';

  Future<void> save(AuthTokens tokens) async {
    await Future.wait([
      _storage.write(key: _accessKey, value: tokens.accessToken),
      _storage.write(key: _refreshKey, value: tokens.refreshToken),
      _storage.write(key: _typeKey, value: tokens.tokenType),
    ]);
  }

  Future<AuthTokens?> read() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    if (access == null || refresh == null) return null;
    final type = await _storage.read(key: _typeKey) ?? 'bearer';
    return AuthTokens(
      accessToken: access,
      refreshToken: refresh,
      tokenType: type,
    );
  }

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _accessKey),
      _storage.delete(key: _refreshKey),
      _storage.delete(key: _typeKey),
    ]);
  }
}
