import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../routing/app_routes.dart';
import '../../../utils/validators.dart';
import '../../core/themes/app_colors.dart';
import '../../core/widgets/notei_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../view_models/register_view_model.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RegisterViewModel(
        authRepository: context.read<AuthRepository>(),
      ),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final viewModel = context.read<RegisterViewModel>();
    final ok = await viewModel.submit(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted || !ok) return;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RegisterViewModel>();

    return AuthScaffold(
      title: 'Criar conta',
      subtitle:
          'É rápido. Vamos preparar tudo para você começar a escanear notas.',
      footer: _LoginPrompt(disabled: viewModel.submitting),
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
                controller: _nameController,
                label: 'Nome',
                hint: 'Como devemos te chamar?',
                icon: Icons.person_outline_rounded,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: Validators.name,
                enabled: !viewModel.submitting,
              ),
              const SizedBox(height: 14),
              NoteiTextField(
                controller: _emailController,
                label: 'E-mail',
                hint: 'voce@exemplo.com',
                icon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.email,
                  AutofillHints.username,
                ],
                validator: Validators.email,
                enabled: !viewModel.submitting,
              ),
              const SizedBox(height: 14),
              NoteiTextField(
                controller: _passwordController,
                label: 'Senha',
                hint: 'Mínimo 8 caracteres',
                icon: Icons.lock_outline_rounded,
                obscure: true,
                canToggleObscure: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
                enabled: !viewModel.submitting,
              ),
              const SizedBox(height: 14),
              NoteiTextField(
                controller: _confirmController,
                label: 'Confirmar senha',
                icon: Icons.lock_outline_rounded,
                obscure: true,
                canToggleObscure: true,
                textInputAction: TextInputAction.done,
                validator: Validators.matches(
                  () => _passwordController.text,
                  message: 'As senhas não conferem.',
                ),
                onSubmitted: (_) => _submit(),
                enabled: !viewModel.submitting,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Criar conta',
                loading: viewModel.submitting,
                icon: Icons.arrow_forward_rounded,
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
              const _TermsHint(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt({required this.disabled});

  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Já tem uma conta?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(width: 6),
        TextButton(
          onPressed: disabled
              ? null
              : () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.login);
                  }
                },
          child: const Text('Entrar'),
        ),
      ],
    );
  }
}

class _TermsHint extends StatelessWidget {
  const _TermsHint();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Ao criar uma conta você concorda com os Termos de Uso e a Política de Privacidade do Notei.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 12,
        height: 1.4,
      ),
    );
  }
}
