import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

class ApiConfig {
  const ApiConfig._();

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8001';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8001';
    }
    return 'http://localhost:8001';
  }

  static const String apiPrefix = '/v1';

  static String get apiBase => '$baseUrl$apiPrefix';
}
