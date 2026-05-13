import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/auth_tokens.dart';
import '../../domain/models/user.dart';
import '../services/api_client.dart';
import '../services/auth_storage.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthRepository extends ChangeNotifier {
  AuthRepository({
    required ApiClient apiClient,
    required AuthStorage authStorage,
  })  : _apiClient = apiClient,
        _authStorage = authStorage;

  final ApiClient _apiClient;
  final AuthStorage _authStorage;

  AuthStatus _status = AuthStatus.unknown;
  User? _currentUser;

  AuthStatus get status => _status;
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> bootstrap() async {
    final tokens = await _authStorage.read();
    if (tokens == null) {
      _setStatus(AuthStatus.unauthenticated);
      return;
    }
    try {
      final user = await _fetchMe();
      _currentUser = user;
      _setStatus(AuthStatus.authenticated);
    } catch (_) {
      await _authStorage.clear();
      _currentUser = null;
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  Future<void> login({required String email, required String password}) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'username': email,
        'password': password,
        'grant_type': 'password',
      },
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        extra: const {'skipAuth': true},
      ),
    );

    _ensureSuccess(response, fallback: 'Falha ao entrar.');

    final tokens = AuthTokens.fromJson(response.data!);
    await _authStorage.save(tokens);
    _currentUser = await _fetchMe();
    _setStatus(AuthStatus.authenticated);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/users',
      data: {'name': name, 'email': email, 'password': password},
      options: Options(extra: const {'skipAuth': true}),
    );

    _ensureSuccess(response, fallback: 'Falha ao criar conta.');

    await login(email: email, password: password);
  }

  Future<void> logout() async {
    final tokens = await _authStorage.read();
    if (tokens != null) {
      try {
        await _apiClient.dio.post(
          '/auth/logout',
          data: {'refresh_token': tokens.refreshToken},
        );
      } catch (_) {
        // Logout local mesmo que o servidor falhe.
      }
    }
    await _authStorage.clear();
    _currentUser = null;
    _setStatus(AuthStatus.unauthenticated);
  }

  Future<User> _fetchMe() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>('/auth/me');
    _ensureSuccess(response, fallback: 'Falha ao carregar perfil.');
    return User.fromJson(response.data!);
  }

  void _ensureSuccess(
    Response<dynamic> response, {
    required String fallback,
  }) {
    final status = response.statusCode ?? 0;
    if (status >= 200 && status < 300) return;
    throw ApiException(
      ApiClient.extractErrorMessage(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
        fallback: fallback,
      ),
      statusCode: status,
    );
  }

  void _setStatus(AuthStatus next) {
    if (_status == next) return;
    _status = next;
    notifyListeners();
  }
}
