class Validators {
  const Validators._();

  static final _emailRegex = RegExp(
    r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$",
  );

  static String? required(String? value, {String field = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field é obrigatório.';
    }
    return null;
  }

  static String? email(String? value) {
    final base = required(value, field: 'E-mail');
    if (base != null) return base;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Informe um e-mail válido.';
    }
    return null;
  }

  static String? password(String? value) {
    final base = required(value, field: 'Senha');
    if (base != null) return base;
    if (value!.length < 8) {
      return 'A senha deve ter pelo menos 8 caracteres.';
    }
    return null;
  }

  static String? name(String? value) {
    final base = required(value, field: 'Nome');
    if (base != null) return base;
    if (value!.trim().length < 2) {
      return 'Nome muito curto.';
    }
    return null;
  }

  static String? Function(String?) matches(
    String Function() other, {
    String message = 'Os valores não conferem.',
  }) {
    return (value) {
      if (value != other()) return message;
      return null;
    };
  }
}
