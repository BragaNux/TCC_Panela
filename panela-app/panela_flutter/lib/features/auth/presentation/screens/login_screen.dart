import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/placeholder_screen.dart';
import '../viewmodels/auth_viewmodel.dart';

enum _AuthMode { login, register }

/// Tela 1g do handoff: login e cadastro numa tela só, alternados por um
/// segmented control — "o cadastro a um toque".
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  _AuthMode _mode = _AuthMode.login;

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _chavePixController = TextEditingController();

  String? _localError;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _chavePixController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final nome = _nomeController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty || (_mode == _AuthMode.register && nome.isEmpty)) {
      setState(() => _localError = 'Preencha os campos obrigatórios.');
      return;
    }
    setState(() => _localError = null);

    final viewModel = context.read<AuthViewModel>();
    final ok = _mode == _AuthMode.login
        ? await viewModel.login(email: email, password: password)
        : await viewModel.register(
            nome: nome,
            email: email,
            password: password,
            chavePix: _chavePixController.text.trim().isEmpty ? null : _chavePixController.text.trim(),
          );

    if (!ok && mounted) {
      // AuthViewModel.errorMessage já guarda o motivo — o build() abaixo
      // escuta o viewmodel e mostra automaticamente.
    }
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PlaceholderScreen(
          title: 'Esqueci a senha',
          icon: LucideIcons.keyRound,
          backIcon: LucideIcons.arrowLeft,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.of(context).padding.top;
    final viewModel = context.watch<AuthViewModel>();
    final error = _localError ?? viewModel.errorMessage;

    return Scaffold(
      backgroundColor: colors.paper,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: colors.inkHeader,
            padding: EdgeInsets.fromLTRB(28, topInset + 52, 28, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/panela_icon_sem_fundo_sem_escrita.png',
                  width: 56,
                  height: 56,
                ),
                const SizedBox(height: 20),
                Text(
                  'Divida a conta sem cobrar ninguém no grupo.',
                  style: AppTypography.display.on(colors.textOnInk),
                ),
                const SizedBox(height: 8),
                Text(
                  'Registre despesas, acompanhe o saldo e resolva tudo direto pelo Pix.',
                  style: AppTypography.body.on(colors.mutedOnInk),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.paper,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Segmented(
                      mode: _mode,
                      onChanged: (mode) => setState(() {
                        _mode = mode;
                        _localError = null;
                      }),
                    ),
                    const SizedBox(height: 20),
                    if (_mode == _AuthMode.register) ...[
                      AppInput(label: 'Nome completo', controller: _nomeController),
                      const SizedBox(height: 14),
                    ],
                    AppInput(
                      label: 'E-mail',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: LucideIcons.mail,
                    ),
                    const SizedBox(height: 14),
                    AppInput(
                      label: 'Senha',
                      controller: _passwordController,
                      obscureText: true,
                      prefixIcon: LucideIcons.lock,
                    ),
                    if (_mode == _AuthMode.register) ...[
                      const SizedBox(height: 14),
                      _ChavePixField(controller: _chavePixController),
                    ],
                    if (_mode == _AuthMode.login) ...[
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: _openForgotPassword,
                          child: Text(
                            'Esqueci a senha',
                            style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(colors.receber),
                          ),
                        ),
                      ),
                    ],
                    if (error != null) ...[
                      const SizedBox(height: 14),
                      Text(error, style: AppTypography.listRowSub.on(colors.pagar)),
                    ],
                    const SizedBox(height: 20),
                    AppButton(
                      label: _mode == _AuthMode.login ? 'Entrar' : 'Criar conta',
                      height: 54,
                      loading: viewModel.submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _mode = _mode == _AuthMode.login ? _AuthMode.register : _AuthMode.login;
                          _localError = null;
                        }),
                        child: Text(
                          _mode == _AuthMode.login ? 'Não tem conta? Criar conta' : 'Já tem conta? Entrar',
                          style: AppTypography.listRowSub.on(colors.textMuted),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.mode, required this.onChanged});

  final _AuthMode mode;
  final ValueChanged<_AuthMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _segmentItem(context, label: 'Entrar', active: mode == _AuthMode.login, onTap: () => onChanged(_AuthMode.login)),
          _segmentItem(context, label: 'Criar conta', active: mode == _AuthMode.register, onTap: () => onChanged(_AuthMode.register)),
        ],
      ),
    );
  }

  Widget _segmentItem(BuildContext context, {required String label, required bool active, required VoidCallback onTap}) {
    final colors = context.colors;
    return Expanded(
      child: Material(
        color: active ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: AppTypography.listRowSub
                  .copyWith(fontSize: 13.5, fontWeight: active ? FontWeight.w600 : FontWeight.w500)
                  .on(active ? colors.text : colors.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChavePixField extends StatelessWidget {
  const _ChavePixField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Chave Pix',
              style: AppTypography.meta.copyWith(fontSize: 12, fontWeight: FontWeight.w600).on(colors.textBody),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.surfaceAlt,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'pode deixar pra depois',
                style: AppTypography.listRowTrailingLegend.on(colors.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: AppSpacing.minTouchTarget + 8,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.input),
            border: Border.all(color: colors.lineStrong),
          ),
          child: Center(
            child: TextField(
              controller: controller,
              style: AppTypography.input.on(colors.text),
              cursorColor: colors.receber,
              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                hintText: 'CPF, e-mail, telefone ou chave aleatória',
                hintStyle: AppTypography.input.on(colors.textMuted),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'É o que permite receber sem ficar mandando chave no grupo.',
          style: AppTypography.listRowSub.on(colors.textMuted),
        ),
      ],
    );
  }
}
