import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../routing/app_routes.dart';
import '../../../utils/validators.dart';
import '../../core/themes/app_colors.dart';
import '../../core/widgets/notei_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../view_models/login_view_model.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LoginViewModel(
        authRepository: context.read<AuthRepository>(),
      ),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final viewModel = context.read<LoginViewModel>();
    final ok = await viewModel.submit(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted || !ok) return;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LoginViewModel>();

    return AuthScaffold(
      title: 'Entrar',
      subtitle:
          'Acesse sua conta para escanear notas e acompanhar suas compras.',
      showTagline: true,
      footer: _RegisterPrompt(disabled: viewModel.submitting),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (viewModel.errorMessage != null) ...[
                AuthErrorBanner(message: viewModel.errorMessage!),
                const SizedBox(height: 16),
              ],
              NoteiTextField(
                controller: _emailController,
                label: 'E-mail',
                hint: 'voce@exemplo.com',
                icon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username, AutofillHints.email],
                validator: Validators.email,
                enabled: !viewModel.submitting,
              ),
              const SizedBox(height: 14),
              NoteiTextField(
                controller: _passwordController,
                label: 'Senha',
                icon: Icons.lock_outline_rounded,
                obscure: true,
                canToggleObscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: (value) => Validators.required(
                  value,
                  field: 'Senha',
                ),
                onSubmitted: (_) => _submit(),
                enabled: !viewModel.submitting,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Entrar',
                loading: viewModel.submitting,
                icon: Icons.arrow_forward_rounded,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegisterPrompt extends StatelessWidget {
  const _RegisterPrompt({required this.disabled});

  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Não tem uma conta?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(width: 6),
        TextButton(
          onPressed: disabled ? null : () => context.push(AppRoutes.register),
          child: const Text('Criar conta'),
        ),
      ],
    );
  }
}
