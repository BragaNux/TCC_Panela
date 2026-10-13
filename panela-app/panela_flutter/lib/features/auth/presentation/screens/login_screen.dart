import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/system_ui.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../../core/widgets/motion.dart';
import '../viewmodels/auth_viewmodel.dart';

enum _AuthMode { login, register }

/// Margem extra que o scroll garante abaixo do campo focado: o suficiente
/// pra o botão "Entrar"/"Criar conta" (54) e um erro logo acima dele ficarem
/// visíveis sobre o teclado, não só o campo.
const _fieldScrollPadding = EdgeInsets.fromLTRB(20, 20, 20, 140);

/// Tela 1g do handoff: login e cadastro numa tela só, alternados por um
/// segmented control — "o cadastro a um toque".
///
/// Herói `ink` e formulário moram num único scroll: com o teclado aberto o
/// `Scaffold` encolhe o corpo e o herói perde a frase de efeito, sobrando
/// espaço pras abas, o campo focado e o botão (achado do piloto: o herói
/// fixo empurrava o botão pra baixo do teclado e cortava as abas).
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

  /// Troca Entrar ⇄ Criar conta limpando qualquer erro da aba anterior (o
  /// "E-mail ou senha inválidos" do login não vale no cadastro).
  void _setMode(_AuthMode mode) {
    if (mode == _mode) return;
    context.read<AuthViewModel>().clearError();
    setState(() {
      _mode = mode;
      _localError = null;
    });
  }

  Future<void> _submit() async {
    final viewModel = context.read<AuthViewModel>();
    if (viewModel.submitting) return;

    final nome = _nomeController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty || (_mode == _AuthMode.register && nome.isEmpty)) {
      setState(() => _localError = 'Preencha os campos obrigatórios.');
      return;
    }
    setState(() => _localError = null);

    // O erro, se houver, fica em AuthViewModel.errorMessage — o build()
    // escuta o viewmodel e mostra sozinho.
    if (_mode == _AuthMode.login) {
      await viewModel.login(email: email, password: password);
    } else {
      final pix = _chavePixController.text.trim();
      await viewModel.register(
        nome: nome,
        email: email,
        password: password,
        chavePix: pix.isEmpty ? null : pix,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    final topInset = media.padding.top;
    final keyboardOpen = media.viewInsets.bottom > 0;
    final viewModel = context.watch<AuthViewModel>();
    final error = _localError ?? viewModel.errorMessage;
    final isLogin = _mode == _AuthMode.login;

    // O herói `ink` vai até o topo (atrás da status bar): ícones claros
    // aqui, nos dois temas — o resto do app usa o estilo do tema.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarOverInk,
      child: Scaffold(
        backgroundColor: colors.paper,
        resizeToAvoidBottomInset: true,
        body: InkStatusBarCover(child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: double.infinity,
                decoration: colors.inkHeader,
                clipBehavior: Clip.hardEdge,
                padding: EdgeInsets.fromLTRB(28, topInset + (keyboardOpen ? 14 : 52), 28, keyboardOpen ? 16 : 30),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Marca grande e apagada no canto: dá textura ao bloco escuro
                    // sem competir com o texto (o fundo liso parecia vazio).
                    if (!keyboardOpen)
                      Positioned(
                        right: -70,
                        bottom: -60,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: 0.08,
                            child: Image.asset('assets/images/panela_icon_sem_fundo_sem_escrita.png', width: 240, height: 240),
                          ),
                        ),
                      ),
                    Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/images/panela_icon_sem_fundo_sem_escrita.png',
                      width: keyboardOpen ? 36 : 56,
                      height: keyboardOpen ? 36 : 56,
                    ),
                    if (!keyboardOpen) ...[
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
                  ],
                ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Segmented(mode: _mode, onChanged: _setMode),
                    const SizedBox(height: 20),
                    if (!isLogin) ...[
                      AppInput(
                        label: 'Nome completo',
                        hint: 'Como seus amigos te chamam',
                        controller: _nomeController,
                        textInputAction: TextInputAction.next,
                        scrollPadding: _fieldScrollPadding,
                      ),
                      const SizedBox(height: 14),
                    ],
                    AppInput(
                      label: 'E-mail',
                      hint: 'voce@email.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: LucideIcons.mail,
                      textInputAction: TextInputAction.next,
                      scrollPadding: _fieldScrollPadding,
                    ),
                    const SizedBox(height: 14),
                    AppInput(
                      label: 'Senha',
                      hint: isLogin ? 'Sua senha' : 'Mínimo de 6 caracteres',
                      controller: _passwordController,
                      obscureText: true,
                      prefixIcon: LucideIcons.lock,
                      // No login a senha é o último campo: Enter envia. No
                      // cadastro ainda vem a chave Pix.
                      textInputAction: isLogin ? TextInputAction.done : TextInputAction.next,
                      onSubmitted: isLogin ? (_) => _submit() : null,
                      scrollPadding: _fieldScrollPadding,
                    ),
                    if (!isLogin) ...[
                      const SizedBox(height: 14),
                      _ChavePixField(controller: _chavePixController, onSubmitted: (_) => _submit()),
                    ],
                    // "Esqueci a senha" saiu: não existe fluxo de recuperação
                    // (nem tela, nem endpoint) — o link levava a um
                    // placeholder (achado M5 do piloto).
                    if (error != null) ...[
                      const SizedBox(height: 14),
                      Text(error, style: AppTypography.listRowSub.on(colors.pagar)),
                    ],
                    const SizedBox(height: 20),
                    AppButton(
                      label: isLogin ? 'Entrar' : 'Criar conta',
                      height: 54,
                      loading: viewModel.submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: GestureDetector(
                        onTap: () => _setMode(isLogin ? _AuthMode.register : _AuthMode.login),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            isLogin ? 'Não tem conta? Criar conta' : 'Já tem conta? Entrar',
                            style: AppTypography.listRowSub.on(colors.textMuted),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )),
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
      child: Semantics(
        selected: active,
        button: true,
        child: AnimatedInkSurface(
          color: active ? colors.surface : colors.surface.withValues(alpha: 0),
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
      ),
    );
  }
}

class _ChavePixField extends StatelessWidget {
  const _ChavePixField({required this.controller, this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String>? onSubmitted;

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
              textInputAction: TextInputAction.done,
              onSubmitted: onSubmitted,
              scrollPadding: _fieldScrollPadding,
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
