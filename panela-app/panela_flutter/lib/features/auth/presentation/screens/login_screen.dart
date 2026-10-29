import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/system_ui.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/motion.dart';
import '../../../legal/terms_screen.dart';
import '../viewmodels/auth_viewmodel.dart';

enum _AuthMode { login, register }

enum _Field { nome, email, senha }

/// Margem extra que o scroll garante abaixo do campo focado: o suficiente
/// pra o botão "Entrar"/"Criar conta" (54) e um erro logo acima dele ficarem
/// visíveis sobre o teclado, não só o campo.
const _fieldScrollPadding = EdgeInsets.fromLTRB(20, 20, 20, 150);

const _minPasswordLength = 6; // `[MinLength(6)]` do `RegisterDto` no backend.

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Frase de apoio sobre `ink`: a mesma "frase explicativa" do herói do
/// Início, mais clara que `mutedOnInk` (que fica para rótulos).
const _kSoftOnInk = Color(0xFFA8AB9F);

/// Tela 1g: boas-vindas + formulário numa folha (plano em
/// `.claude/PLANO_LOGIN.md`).
///
/// - **Boas-vindas** (fundo `ink`): a marca uma vez só no canto, a ilustração
///   que diz o que o app faz (um cupom cortado pela tesoura em 3 partes, uma
///   pra cada pessoa, sem nome, valor ou Pix inventados), o título "Divida a
///   conta, não a amizade." e dois botões no rodapé, ao alcance do polegar:
///   "Criar conta" e "Já tenho conta" (padrão de Spotify, Revolut, Nubank).
///   Versões recusadas pelo autor: marca-d'água repetindo o logo, cartão de
///   exemplo com Pix, anéis soltos e o selo com o nome no arco.
/// - **Folha do formulário**: sobe por cima da boas-vindas (fundo escurece),
///   fecha no "x", no BACK, tocando fora ou arrastando pra baixo. Cadastro
///   pede só nome, e-mail e senha (Pix fica pro Perfil). Validação inline só
///   depois de sair do campo ou ao enviar; tentativa recusada balança e vibra.
/// - A folha fica **sempre montada** (escondida quando fechada): os campos
///   nunca são recriados no meio do toque (bug antigo: o foco caía e o
///   teclado fechava sozinho). Com o teclado aberto, só a folha sobe; a
///   boas-vindas fica parada atrás.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  // Chaves pros testes de widget ("Criar conta" aparece em mais de um lugar).
  static const registerCtaKey = ValueKey('auth-cta-register');
  static const loginCtaKey = ValueKey('auth-cta-login');
  static const submitKey = ValueKey('auth-submit');
  static const switchModeKey = ValueKey('auth-switch-mode');
  static const closeSheetKey = ValueKey('auth-close-sheet');
  static const termsCheckKey = ValueKey('auth-terms-check');

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  _AuthMode _mode = _AuthMode.login;

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  /// Campos que já perderam o foco com algo digitado: só eles mostram erro
  /// antes da primeira tentativa de envio.
  final _touched = <_Field>{};
  bool _submitted = false;

  /// "Li e aceito os Termos" (LGPD): sem ele o cadastro não sai.
  bool _acceptedTerms = false;

  /// Folha aberta (ou animando). Fechada, ela continua montada e escondida.
  bool _sheetOpen = false;
  late final AnimationController _sheet =
      AnimationController(vsync: this, duration: AppMotion.page, reverseDuration: AppMotion.pageReverse);
  late final Animation<double> _sheetCurve =
      CurvedAnimation(parent: _sheet, curve: AppMotion.emphasized, reverseCurve: AppMotion.exit);

  /// Quanto a folha foi arrastada pra baixo pela alça.
  double _drag = 0;
  bool _dragging = false;

  /// Balanço curto do formulário quando a tentativa não passa: o mesmo "não"
  /// da tela de bloqueio do celular.
  late final AnimationController _shake = AnimationController(vsync: this, duration: AppMotion.slow);

  bool get _isLogin => _mode == _AuthMode.login;

  @override
  void dispose() {
    _sheet.dispose();
    _shake.dispose();
    _nomeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _openSheet(_AuthMode mode) {
    AppHaptics.selection();
    context.read<AuthViewModel>().clearError();
    setState(() {
      _mode = mode;
      _sheetOpen = true;
      _drag = 0;
      _submitted = false;
      _touched.clear();
    });
    if (AppMotion.reduced(context)) {
      _sheet.value = 1;
    } else {
      _sheet.forward();
    }
  }

  Future<void> _closeSheet() async {
    if (!_sheetOpen) return;
    FocusScope.of(context).unfocus();
    if (AppMotion.reduced(context)) {
      _sheet.value = 0;
    } else {
      await _sheet.reverse();
    }
    if (!mounted) return;
    setState(() {
      _sheetOpen = false;
      _drag = 0;
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragging = true;
      _drag = math.max(0, _drag + details.delta.dy);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final close = _drag > 110 || (details.primaryVelocity ?? 0) > 700;
    setState(() {
      _dragging = false;
      if (!close) _drag = 0;
    });
    if (close) _closeSheet();
  }

  /// Troca Entrar ⇄ Criar conta dentro da folha limpando erros do modo
  /// anterior (o "E-mail ou senha inválidos" do login não vale no cadastro).
  /// O que já foi digitado em e-mail e senha continua.
  void _setMode(_AuthMode mode) {
    if (mode == _mode) return;
    AppHaptics.selection();
    context.read<AuthViewModel>().clearError();
    setState(() {
      _mode = mode;
      _submitted = false;
      _touched.clear();
    });
  }

  TextEditingController _controllerFor(_Field field) => switch (field) {
        _Field.nome => _nomeController,
        _Field.email => _emailController,
        _Field.senha => _passwordController,
      };

  String? _validate(_Field field) {
    final value = _controllerFor(field).text;
    switch (field) {
      case _Field.nome:
        if (_isLogin) return null;
        return value.trim().isEmpty ? 'Digite seu nome.' : null;
      case _Field.email:
        final email = value.trim();
        if (email.isEmpty) return 'Digite seu e-mail.';
        if (!_emailPattern.hasMatch(email)) return 'Confira o e-mail. Exemplo: voce@email.com';
        return null;
      case _Field.senha:
        if (value.isEmpty) return _isLogin ? 'Digite sua senha.' : 'Crie uma senha.';
        if (!_isLogin && value.length < _minPasswordLength) {
          return 'A senha precisa de pelo menos $_minPasswordLength caracteres.';
        }
        return null;
    }
  }

  String? _errorFor(_Field field) => _submitted || _touched.contains(field) ? _validate(field) : null;

  void _onFocusChange(_Field field, bool focused) {
    if (focused || _touched.contains(field)) return;
    // Sair de um campo vazio não acusa nada: "obrigatório" só ao enviar.
    if (_controllerFor(field).text.trim().isEmpty) return;
    setState(() => _touched.add(field));
  }

  void _onChanged(String _) {
    // O erro do servidor fala da tentativa anterior: some quando a pessoa
    // começa a corrigir. O `setState` reavalia os erros inline já visíveis
    // (e a regra de tamanho da senha no cadastro).
    context.read<AuthViewModel>().clearError();
    setState(() {});
  }

  Future<void> _submit() async {
    final viewModel = context.read<AuthViewModel>();
    if (viewModel.submitting) return;

    setState(() => _submitted = true);
    final fields = _isLogin ? const [_Field.email, _Field.senha] : _Field.values;
    if (fields.any((f) => _validate(f) != null) || (!_isLogin && !_acceptedTerms)) {
      _reject();
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // O erro, se houver, fica em AuthViewModel.errorMessage: o build()
    // escuta o viewmodel e mostra sozinho, logo acima do botão.
    final bool ok;
    if (_isLogin) {
      ok = await viewModel.login(email: email, password: password);
    } else {
      // Sem chave Pix no cadastro: a pessoa cadastra depois no Perfil.
      ok = await viewModel.register(
        nome: _nomeController.text.trim(),
        email: email,
        password: password,
        aceitouTermos: _acceptedTerms,
      );
    }
    if (!mounted) return;
    if (ok) {
      AppHaptics.success();
      TextInput.finishAutofillContext();
    } else {
      _reject();
    }
  }

  void _reject() {
    AppHaptics.error();
    if (!AppMotion.reduced(context)) _shake.forward(from: 0);
  }

  /// Oscilação amortecida: 2,5 idas e voltas, no máximo 6 px.
  double get _shakeOffset {
    final t = _shake.value;
    if (t == 0 || t == 1) return 0;
    return math.sin(t * math.pi * 5) * 6 * (1 - t);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarOverInk,
      child: PopScope(
        canPop: !_sheetOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _closeSheet();
        },
        child: Scaffold(
          backgroundColor: colors.ink,
          // O teclado só mexe na folha (ver `_buildSheet`); a boas-vindas
          // fica parada atrás.
          resizeToAvoidBottomInset: false,
          body: EntranceGroup(
            child: Stack(
              children: [
                Positioned.fill(
                  child: _Welcome(
                    onRegister: () => _openSheet(_AuthMode.register),
                    onLogin: () => _openSheet(_AuthMode.login),
                  ),
                ),
                if (_sheetOpen)
                  Positioned.fill(
                    child: FadeTransition(
                      opacity: _sheetCurve,
                      child: GestureDetector(
                        onTap: _closeSheet,
                        child: const ColoredBox(color: Color(0x80000000)),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Visibility(
                    visible: _sheetOpen,
                    maintainState: true,
                    child: _buildSheet(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheet(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final maxHeight = math.max(240.0, media.size.height - media.padding.top - 12 - keyboard);
    const radius = BorderRadius.vertical(top: Radius.circular(AppRadius.sheet));

    return AnimatedBuilder(
      animation: _sheetCurve,
      builder: (context, child) => FractionalTranslation(translation: Offset(0, 1 - _sheetCurve.value), child: child),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: _drag),
        duration: _dragging ? Duration.zero : AppMotion.durationOf(context, AppMotion.fast),
        curve: AppMotion.standard,
        builder: (context, drag, child) => Transform.translate(offset: Offset(0, drag), child: child),
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: radius,
                boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, -4))],
              ),
              child: CustomPaint(
                foregroundPainter: _SheetEdgePainter(colors.inkEdge),
                child: Material(
                  color: colors.paper,
                  borderRadius: radius,
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(24, 0, 24, 20 + (keyboard > 0 ? 0 : media.viewPadding.bottom)),
                    child: AnimatedBuilder(
                      animation: _shake,
                      builder: (context, child) => Transform.translate(offset: Offset(_shakeOffset, 0), child: child),
                      child: _buildForm(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final colors = context.colors;
    final viewModel = context.watch<AuthViewModel>();
    final serverError = viewModel.errorMessage;
    final passwordError = _errorFor(_Field.senha);
    final fast = AppMotion.durationOf(context, AppMotion.fast);

    final String buttonLabel;
    if (viewModel.submitting) {
      buttonLabel = _isLogin ? 'Entrando' : 'Criando conta';
    } else {
      buttonLabel = _isLogin ? 'Entrar' : 'Criar conta';
    }

    Widget swap(Widget child) => AnimatedSwitcher(
          duration: fast,
          layoutBuilder: (current, previous) => Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
          child: child,
        );

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Alça + título: é por aqui que se arrasta a folha pra baixo.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(color: colors.lineStrong, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: swap(
                        Text(
                          _isLogin ? 'Entrar' : 'Criar conta',
                          key: ValueKey(_mode),
                          style: AppTypography.screenTitle.copyWith(fontSize: 22).on(colors.text),
                        ),
                      ),
                    ),
                    Tooltip(
                      message: 'Fechar',
                      child: SizedBox(
                        width: AppSpacing.minTouchTarget,
                        height: AppSpacing.minTouchTarget,
                        child: Material(
                          color: colors.surfaceAlt,
                          borderRadius: BorderRadius.circular(AppRadius.chip + 2),
                          child: InkWell(
                            key: LoginScreen.closeSheetKey,
                            borderRadius: BorderRadius.circular(AppRadius.chip + 2),
                            onTap: _closeSheet,
                            child: Icon(LucideIcons.x, size: 18, color: colors.textBody),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                swap(
                  Text(
                    _isLogin ? 'Use o e-mail e a senha da sua conta.' : 'Leva menos de um minuto: nome, e-mail e senha.',
                    key: ValueKey(_mode),
                    style: AppTypography.body.on(colors.textMuted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          RevealSize(
            visible: !_isLogin,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AppInput(
                label: 'Nome completo',
                hint: 'Como seus amigos te chamam',
                controller: _nomeController,
                prefixIcon: LucideIcons.userRound,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
                scrollPadding: _fieldScrollPadding,
                errorText: _errorFor(_Field.nome),
                onChanged: _onChanged,
                onFocusChange: (f) => _onFocusChange(_Field.nome, f),
              ),
            ),
          ),
          AppInput(
            label: 'E-mail',
            hint: 'voce@email.com',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: LucideIcons.mail,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            scrollPadding: _fieldScrollPadding,
            errorText: _errorFor(_Field.email),
            onChanged: _onChanged,
            onFocusChange: (f) => _onFocusChange(_Field.email, f),
          ),
          const SizedBox(height: 14),
          AppInput(
            // Chave por modo: o campo é recriado ao trocar, então o "olho"
            // volta a esconder a senha e a dica nova aparece.
            key: ValueKey('senha-$_mode'),
            label: 'Senha',
            hint: _isLogin ? 'Sua senha' : 'Crie uma senha',
            controller: _passwordController,
            obscureText: true,
            prefixIcon: LucideIcons.lock,
            autofillHints: [_isLogin ? AutofillHints.password : AutofillHints.newPassword],
            // A senha é o último campo nos dois modos: Enter envia.
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            scrollPadding: _fieldScrollPadding,
            errorText: passwordError,
            onChanged: _onChanged,
            onFocusChange: (f) => _onFocusChange(_Field.senha, f),
          ),
          // No cadastro, a regra da senha fica à vista e "acende" quando é
          // cumprida, em vez de só aparecer como erro depois.
          RevealSize(
            visible: !_isLogin && passwordError == null,
            child: _PasswordRule(met: _passwordController.text.length >= _minPasswordLength),
          ),
          RevealSize(
            visible: !_isLogin,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: _TermsConsent(
                accepted: _acceptedTerms,
                showError: _submitted && !_acceptedTerms,
                onChanged: (v) => setState(() => _acceptedTerms = v),
                onOpenTerms: () => TermsScreen.open(context),
              ),
            ),
          ),
          // "Esqueci a senha" não existe: não há fluxo de recuperação (nem
          // tela, nem endpoint), o link levava a um placeholder (achado M5).
          RevealSize(
            visible: serverError != null,
            contentKey: serverError,
            duration: AppMotion.fast,
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: _ServerError(message: serverError ?? ''),
            ),
          ),
          const SizedBox(height: 22),
          AppButton(
            key: LoginScreen.submitKey,
            label: buttonLabel,
            height: 54,
            loading: viewModel.submitting,
            onPressed: _submit,
          ),
          const SizedBox(height: 6),
          _ModeSwitch(
            key: LoginScreen.switchModeKey,
            isLogin: _isLogin,
            onTap: () => _setMode(_isLogin ? _AuthMode.register : _AuthMode.login),
          ),
        ],
      ),
    );
  }
}

/// Boas-vindas: marca no canto, a ilustração do cupom dividido, o título e
/// os dois botões no rodapé.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.onRegister, required this.onLogin});

  final VoidCallback onRegister;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(24, media.padding.top + 12, 24, 20 + media.viewPadding.bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Entrance(index: 0, child: Align(alignment: Alignment.centerLeft, child: _Brand())),
          // A ilustração ocupa o espaço que sobra: cresce até ~1,25x em tela
          // alta e encolhe em tela baixa.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: LayoutBuilder(
                builder: (context, box) {
                  const base = _ReceiptPainter.canvasSize;
                  final scale = math.min(1.25, math.min(box.maxWidth / base.width, box.maxHeight / base.height));
                  return Center(
                    child: SizedBox(
                      width: base.width * scale,
                      height: base.height * scale,
                      child: const FittedBox(child: _SplitReceipt()),
                    ),
                  );
                },
              ),
            ),
          ),
          Entrance(
            index: 1,
            child: Semantics(
              header: true,
              child: Text(
                'Divida a conta,\nnão a amizade.',
                style: AppTypography.display.copyWith(fontSize: 32, height: 1.1).on(colors.textOnInk),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Entrance(
            index: 2,
            child: Text(
              'Lance os gastos da turma e veja na hora quem deve quanto pra quem.',
              style: AppTypography.body.copyWith(fontSize: 15, height: 1.45).on(_kSoftOnInk),
            ),
          ),
          const SizedBox(height: 28),
          Entrance(
            index: 3,
            child: AppButton(key: LoginScreen.registerCtaKey, label: 'Criar conta', height: 54, onPressed: onRegister),
          ),
          const SizedBox(height: 10),
          Entrance(
            index: 4,
            child: AppButton(
              key: LoginScreen.loginCtaKey,
              label: 'Já tenho conta',
              variant: AppButtonVariant.ghostOnInk,
              height: 54,
              onPressed: onLogin,
            ),
          ),
          const SizedBox(height: 6),
          Entrance(
            index: 5,
            child: Center(
              child: TextButton(
                onPressed: () => TermsScreen.open(context),
                style: TextButton.styleFrom(
                  foregroundColor: _kSoftOnInk,
                  minimumSize: const Size(0, AppSpacing.minTouchTarget),
                ),
                child: Text(
                  'Termos de Uso e Política de Privacidade',
                  style: AppTypography.listRowSub.copyWith(decoration: TextDecoration.underline).on(_kSoftOnInk),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A marca uma vez só, com o nome ao lado (identidade, não enfeite).
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'Panela',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // O PNG tem respiro em volta da panela: 44 aqui = ~30 de desenho.
          Image.asset('assets/images/panela_icon_sem_fundo_sem_escrita.png', width: 44, height: 44),
          const SizedBox(width: 6),
          Text(
            'Panela',
            style: AppTypography.screenTitle.copyWith(fontSize: 20, letterSpacing: -0.4).on(colors.textOnInk),
          ),
        ],
      ),
    );
  }
}

/// A ilustração da boas-vindas: o que o app faz, sem palavras. Um cupom (a
/// conta) entra, uma tesoura corta duas linhas, as três tiras se afastam e
/// embaixo de cada uma aparece uma pessoa. A barra do TOTAL é cortada junto.
/// Nada de número, nome ou Pix: só barras abstratas.
///
/// Uma vez só (~2,2 s, nada bloqueia o toque) e depois fica parada; sem loop
/// (também travaria o `pumpAndSettle` dos testes). Com reduzir movimento, já
/// nasce no estado final.
class _SplitReceipt extends StatefulWidget {
  const _SplitReceipt();

  @override
  State<_SplitReceipt> createState() => _SplitReceiptState();
}

class _SplitReceiptState extends State<_SplitReceipt> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: _ReceiptPainter.canvasSize,
          painter: _ReceiptPainter(
            progress: _controller,
            totalStyle: AppTypography.label.copyWith(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.2),
          ),
        ),
      ),
    );
  }
}

class _ReceiptPainter extends CustomPainter {
  _ReceiptPainter({required this.progress, required this.totalStyle}) : super(repaint: progress);

  final Animation<double> progress;
  final TextStyle totalStyle;

  static const canvasSize = Size(280, 312);

  // Cupom: papel claro nos dois temas (é um objeto), base serrilhada.
  static const _w = 188.0;
  static const _body = 196.0;
  static const _teeth = 14;
  static const _depth = 7.0;
  static const _origin = Offset(46, 22);

  static final _paper = AppColors.light.surface;
  static final _ink = AppColors.light.ink;

  /// Verdes da barra de participação no escuro: leem bem sobre `ink`.
  static final _people = AppColors.dark.share.take(3).toList();

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    double phase(double from, double to, [Curve curve = Curves.easeOutCubic]) =>
        curve.transform(((p - from) / (to - from)).clamp(0.0, 1.0));

    final appear = phase(0, 0.18);
    final cuts = [phase(0.2, 0.36, Curves.easeInOutCubic), phase(0.34, 0.5, Curves.easeInOutCubic)];
    final split = phase(0.52, 0.76, AppMotion.emphasized);

    const third = _w / 3;
    const dx = [-18.0, 0.0, 18.0];
    const dy = [6.0, -4.0, 8.0];
    const turn = [-5.0, 0.0, 5.0];

    canvas.save();
    canvas.translate(_origin.dx, _origin.dy + (1 - appear) * 20);
    if (appear < 1) {
      canvas.saveLayer(
        Rect.fromLTWH(-40, -40, _w + 80, _body + 120),
        Paint()..color = Color.fromRGBO(0, 0, 0, appear),
      );
    }

    // As três tiras: o cupom inteiro desenhado três vezes, cada vez recortado
    // na sua coluna e deslocado/girado pela fase de separação.
    for (var i = 0; i < 3; i++) {
      final column = Rect.fromLTWH(i * third, -30, third, _body + _depth + 60);
      final pivot = Offset(column.center.dx, _body / 2);
      canvas
        ..save()
        ..translate(pivot.dx + dx[i] * split, pivot.dy + dy[i] * split)
        ..rotate(turn[i] * split * math.pi / 180)
        ..translate(-pivot.dx, -pivot.dy)
        ..clipRect(column.inflate(0.5));
      _drawReceipt(canvas);
      canvas.restore();
    }

    // Linhas de corte com a tesoura na ponta (somem quando as tiras se
    // separam: aí a própria fresta vira o corte).
    final lineAlpha = 1 - split;
    if (lineAlpha > 0) {
      for (var i = 0; i < 2; i++) {
        final t = cuts[i];
        if (t <= 0) continue;
        final x = third * (i + 1);
        final end = -6 + (_body + _depth + 12) * t;
        _dashed(canvas, Offset(x, -6), Offset(x, end), _ink.withValues(alpha: 0.5 * lineAlpha));
        if (t < 1) _scissors(canvas, Offset(x, end));
      }
    }

    // A turma: uma pessoa embaixo de cada tira.
    for (var i = 0; i < 3; i++) {
      final t = phase(0.68 + i * 0.07, 0.86 + i * 0.07, AppMotion.emphasized);
      if (t <= 0) continue;
      final center = Offset(third * (i + 0.5) + dx[i] * split, _body + _depth + 34 + dy[i] * split);
      final r = 18 * (0.6 + 0.4 * t);
      canvas.drawCircle(center, r, Paint()..color = _people[i].withValues(alpha: t));
      _icon(canvas, LucideIcons.user, center, 17 * (0.6 + 0.4 * t), _ink.withValues(alpha: t));
    }

    if (appear < 1) canvas.restore();
    canvas.restore();
  }

  Path _outline() {
    const tooth = _w / _teeth;
    final path = Path()
      ..moveTo(0, 14)
      ..arcToPoint(const Offset(14, 0), radius: const Radius.circular(14))
      ..lineTo(_w - 14, 0)
      ..arcToPoint(const Offset(_w, 14), radius: const Radius.circular(14))
      ..lineTo(_w, _body);
    for (var i = _teeth - 1; i >= 0; i--) {
      path
        ..lineTo(i * tooth + tooth / 2, _body + _depth)
        ..lineTo(i * tooth, _body);
    }
    return path..close();
  }

  void _drawReceipt(Canvas canvas) {
    // Sem sombra: sobre o `ink` ela não ajuda, e recortada por tira virava
    // um retângulo escuro embaixo de cada pedaço.
    canvas.drawPath(_outline(), Paint()..color = _paper);

    void bar(double x, double y, double w, double h, double alpha) => canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(h / 2)),
          Paint()..color = _ink.withValues(alpha: alpha),
        );

    // Cabeçalho do cupom (a "loja"), centralizado.
    bar((_w - 76) / 2, 20, 76, 8, 0.16);
    bar((_w - 48) / 2, 34, 48, 6, 0.09);
    _dashed(canvas, const Offset(16, 54), const Offset(_w - 16, 54), _ink.withValues(alpha: 0.2));

    // Itens: descrição à esquerda, valor à direita (só barras).
    const left = [78.0, 58.0, 88.0, 64.0];
    const right = [30.0, 24.0, 38.0, 28.0];
    for (var i = 0; i < 4; i++) {
      final y = 70.0 + i * 22;
      bar(16, y, left[i], 7, 0.13);
      bar(_w - 16 - right[i], y, right[i], 7, 0.32);
    }
    _dashed(canvas, const Offset(16, 162), const Offset(_w - 16, 162), _ink.withValues(alpha: 0.2));

    // TOTAL: a barra mais forte, que a tesoura também divide.
    final total = TextPainter(
      text: TextSpan(text: 'TOTAL', style: totalStyle.copyWith(color: _ink.withValues(alpha: 0.85))),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    total.paint(canvas, Offset(16, 177 - total.height / 2));
    total.dispose();
    bar(_w - 16 - 74, 172, 74, 10, 0.85);
  }

  void _dashed(Canvas canvas, Offset from, Offset to, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final length = (to - from).distance;
    if (length <= 0) return;
    final dir = (to - from) / length;
    for (var d = 0.0; d < length; d += 9) {
      canvas.drawLine(from + dir * d, from + dir * math.min(d + 4.5, length), paint);
    }
  }

  void _scissors(Canvas canvas, Offset at) {
    canvas.drawCircle(at, 15, Paint()..color = _people.first);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(math.pi / 2);
    _icon(canvas, LucideIcons.scissors, Offset.zero, 17, _ink);
    canvas.restore();
  }

  void _icon(Canvas canvas, IconData icon, Offset center, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(fontFamily: icon.fontFamily, package: icon.fontPackage, fontSize: size, color: color),
      ),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_ReceiptPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.totalStyle != totalStyle;
}

/// Arco de cima da folha no escuro: `ink` e `paper` quase se confundem, então
/// a mesma borda `inkEdge` dos headers desenha o contorno (no claro ela é
/// transparente).
class _SheetEdgePainter extends CustomPainter {
  const _SheetEdgePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    const r = AppRadius.sheet;
    final path = Path()
      ..moveTo(0, r)
      ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
      ..lineTo(size.width - r, 0)
      ..arcToPoint(Offset(size.width, r), radius: const Radius.circular(r));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_SheetEdgePainter oldDelegate) => oldDelegate.color != color;
}

/// Aceite dos Termos no cadastro: caixa de 24 (mesmo desenho do app) e o
/// texto com o link que abre o documento. Sem marcar, o envio balança e
/// aparece o motivo embaixo.
class _TermsConsent extends StatelessWidget {
  const _TermsConsent({
    required this.accepted,
    required this.showError,
    required this.onChanged,
    required this.onOpenTerms,
  });

  final bool accepted;
  final bool showError;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenTerms;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = AppTypography.body.copyWith(fontSize: 13.5, height: 1.4, color: colors.textBody);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              checked: accepted,
              label: 'Li e aceito os Termos de Uso e a Política de Privacidade',
              child: InkWell(
                key: LoginScreen.termsCheckKey,
                borderRadius: BorderRadius.circular(8),
                onTap: () => onChanged(!accepted),
                child: SizedBox(
                  width: AppSpacing.minTouchTarget - 8,
                  height: AppSpacing.minTouchTarget - 8,
                  child: Center(
                    child: AnimatedContainer(
                      duration: AppMotion.durationOf(context, AppMotion.fast),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: accepted ? colors.receberSolid : colors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: accepted ? colors.receberSolid : (showError ? colors.pagar : colors.lineStrong),
                          width: 1.5,
                        ),
                      ),
                      child: accepted ? const Icon(LucideIcons.check, size: 15, color: Colors.white) : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Text.rich(
                  TextSpan(
                    style: base,
                    children: [
                      const TextSpan(text: 'Li e aceito os '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: onOpenTerms,
                          child: Text(
                            'Termos de Uso e a Política de Privacidade',
                            style: base.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (showError)
          Padding(
            padding: const EdgeInsets.only(left: 44, top: 2),
            child: Text(
              'Pra criar a conta, aceite os Termos.',
              style: AppTypography.listRowSub.on(colors.pagar),
            ),
          ),
      ],
    );
  }
}

/// "Não tem conta? Criar conta" / "Já tem conta? Entrar", no pé da folha.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({super.key, required this.isLogin, required this.onTap});

  final bool isLogin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = AppTypography.meta.copyWith(fontSize: 13.5);
    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              widthFactor: 1,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: isLogin ? 'Não tem conta? ' : 'Já tem conta? ', style: base.on(colors.textMuted)),
                    TextSpan(
                      text: isLogin ? 'Criar conta' : 'Entrar',
                      style: base.copyWith(fontWeight: FontWeight.w700).on(colors.text),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Regra da senha no cadastro: cinza enquanto não cumpre, verde com o check
/// quando passa dos [_minPasswordLength] caracteres.
class _PasswordRule extends StatelessWidget {
  const _PasswordRule({required this.met});

  final bool met;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = met ? colors.receber : colors.textMuted;
    final fast = AppMotion.durationOf(context, AppMotion.fast);
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 2),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: fast,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: Tween(begin: 0.6, end: 1.0).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              met ? LucideIcons.circleCheck : LucideIcons.circle,
              key: ValueKey(met),
              size: 14,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          AnimatedDefaultTextStyle(
            duration: fast,
            style: AppTypography.listRowSub.on(color),
            child: const Text('Pelo menos $_minPasswordLength caracteres'),
          ),
        ],
      ),
    );
  }
}

/// Erro do servidor (credencial errada, e-mail já cadastrado, rede), logo
/// acima do botão que o causou.
class _ServerError extends StatelessWidget {
  const _ServerError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
        decoration: BoxDecoration(
          color: colors.pagarBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.pagar.withValues(alpha: 0.18)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(LucideIcons.circleAlert, size: 16, color: colors.pagar),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppTypography.meta.copyWith(fontWeight: FontWeight.w500, height: 1.35).on(colors.pagar),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
