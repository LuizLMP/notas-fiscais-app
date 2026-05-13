import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/api_client.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required AuthRepository authRepository})
      : _authRepository = authRepository;

  final AuthRepository _authRepository;

  bool _submitting = false;
  String? _errorMessage;

  bool get submitting => _submitting;
  String? get errorMessage => _errorMessage;

  Future<bool> submit({
    required String email,
    required String password,
  }) async {
    if (_submitting) return false;
    _setSubmitting(true);
    _setError(null);
    try {
      await _authRepository.login(
        email: email.trim(),
        password: password,
      );
      return true;
    } catch (error) {
      _setError(ApiClient.extractErrorMessage(
        error,
        fallback: 'Não foi possível entrar. Verifique suas credenciais.',
      ));
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  void clearError() => _setError(null);

  void _setSubmitting(bool value) {
    if (_submitting == value) return;
    _submitting = value;
    notifyListeners();
  }

  void _setError(String? value) {
    if (_errorMessage == value) return;
    _errorMessage = value;
    notifyListeners();
  }
}
