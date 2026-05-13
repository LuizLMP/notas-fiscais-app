import 'package:dio/dio.dart';

import '../../config/api_config.dart';
import 'auth_storage.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({required AuthStorage authStorage})
      : _authStorage = authStorage,
        dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.apiBase,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
            contentType: Headers.jsonContentType,
            responseType: ResponseType.json,
            validateStatus: (status) => status != null && status < 500,
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final tokens = await _authStorage.read();
          if (tokens != null && options.extra['skipAuth'] != true) {
            options.headers['Authorization'] =
                '${tokens.tokenType.isEmpty ? 'Bearer' : _capitalize(tokens.tokenType)} ${tokens.accessToken}';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio dio;
  final AuthStorage _authStorage;

  static String _capitalize(String value) =>
      value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

  static String extractErrorMessage(Object error, {String? fallback}) {
    final defaultMessage =
        fallback ?? 'Não foi possível completar a operação. Tente novamente.';
    if (error is ApiException) return error.message;
    if (error is DioException) {
      final response = error.response;
      if (response != null) {
        return _messageFromBody(response.data) ?? defaultMessage;
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Tempo de conexão esgotado. Verifique sua internet.';
        case DioExceptionType.connectionError:
          return 'Não foi possível conectar ao servidor.';
        default:
          return defaultMessage;
      }
    }
    return defaultMessage;
  }

  static String? _messageFromBody(dynamic data) {
    if (data is Map<String, dynamic>) {
      final detail = data['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map<String, dynamic>) {
          final msg = first['msg'];
          if (msg is String) return msg;
        }
      }
    }
    return null;
  }
}
