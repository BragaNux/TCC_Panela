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

/// Trilha do segmentado Entrar/Criar conta no tema claro (handoff 1g).
const _kSegmentTrackLight = Color(0xFFE6E2D8);

/// Tela 1g: entrar e criar conta numa tela só.
///
/// - **Herói `ink`** com a marca uma vez só, o título que diz o valor do app e
///   uma frase por modo. O fundo tem anéis concêntricos bem discretos (a
///   panela vista de cima): textura, não ícone, e nenhum dado. Duas versões
///   anteriores foram descartadas pelo autor: uma com a marca repetida como
///   marca d'água ("dois ícones iguais") e outra com um cartão de exemplo
///   ("Marina vai te pagar, via Pix"): nome, valor e Pix antes do login
///   confundem.
/// - **Folha `paper`** de cantos arredondados ancorada embaixo, com o
///   segmentado Entrar | Criar conta do handoff (o modo fica explícito logo
///   de cara, em vez de um link no rodapé).
/// - Cadastro enxuto: nome, e-mail e senha. A chave Pix não é pedida aqui (é
///   opcional no backend e se cadastra depois no Perfil, que já valida).
/// - Validação inline só depois de o campo perder o foco (com algo digitado)
///   ou ao tentar enviar; a partir daí o erro acompanha a digitação. Tentativa
///   recusada: o formulário balança de leve e o aparelho vibra.
/// - Teclado aberto: o título recolhe e sobra a marca, com a folha logo acima
///   do teclado. **A folha nunca muda de posição na árvore**: uma versão
///   anterior tirava o título da mesma `Column` do formulário e o Flutter
///   recriava os campos no meio do toque (o foco caía e o teclado fechava).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  _AuthMode _mode = _AuthMode.login;

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  /// Campos que já perderam o foco com algo digitado: só eles mostram erro
  /// antes da primeira tentativa de envio.
  final _touched = <_Field>{};
  bool _submitted = false;

  /// Balanço curto do formulário quando a tentativa não passa: o mesmo "não"
  /// da tela de bloqueio do celular.
  late final AnimationController _shake = AnimationController(vsync: this, duration: AppMotion.slow);

  bool get _isLogin => _mode == _AuthMode.login;

  @override
  void dispose() {
    _shake.dispose();
    _nomeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Troca Entrar ⇄ Criar conta limpando erros do modo anterior (o "E-mail
  /// ou senha inválidos" do login não vale no cadastro). O que já foi
  /// digitado em e-mail e senha continua.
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
    if (fields.any((f) => _validate(f) != null)) {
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
      ok = await viewModel.register(nome: _nomeController.text.trim(), email: email, password: password);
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
    // Lido acima do Scaffold: dentro do `body` o Scaffold já descontou o
    // teclado e `viewInsets` chega zerado.
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;
    // `viewPadding`: com o teclado fechado, a folha passa por trás da barra de
    // gestos; aberto, o teclado já cobre essa faixa.
    final bottomSafe = keyboardOpen ? 0.0 : media.viewPadding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarOverInk,
      child: Scaffold(
        backgroundColor: colors.paper,
        body: EntranceGroup(
          child: CustomScrollView(
            slivers: [
              // Sem corpo rolável: em tela alta a folha fica ancorada embaixo e
              // o herói ocupa o resto; em tela baixa (ou com o teclado aberto e
              // pouco espaço) tudo rola junto e o campo focado continua à vista.
              SliverFillRemaining(
                hasScrollBody: false,
                child: ColoredBox(
                  color: colors.ink,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _Hero(isLogin: _isLogin, collapsed: keyboardOpen, topInset: media.padding.top),
                      ),
                      _Sheet(bottomPadding: 24 + bottomSafe, child: _buildForm(context)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final serverError = viewModel.errorMessage;
    final passwordError = _errorFor(_Field.senha);

    final String buttonLabel;
    if (viewModel.submitting) {
      buttonLabel = _isLogin ? 'Entrando' : 'Criando conta';
    } else {
      buttonLabel = _isLogin ? 'Entrar' : 'Criar conta';
    }

    return Entrance(
      index: 3,
      child: AnimatedBuilder(
        animation: _shake,
        builder: (context, child) => Transform.translate(offset: Offset(_shakeOffset, 0), child: child),
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ModeSegmented(isLogin: _isLogin, onChanged: _setMode),
              const SizedBox(height: 22),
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
              // "Esqueci a senha" saiu: não existe fluxo de recuperação (nem
              // tela, nem endpoint), o link levava a um placeholder (achado M5
              // do piloto).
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
                label: buttonLabel,
                height: 54,
                loading: viewModel.submitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Herói `ink`: marca no topo, título e frase embaixo (logo acima da folha) e
/// os anéis no fundo. [collapsed] (teclado aberto) recolhe título e frase.
class _Hero extends StatelessWidget {
  const _Hero({required this.isLogin, required this.collapsed, required this.topInset});

  final bool isLogin;
  final bool collapsed;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reveal = AppMotion.durationOf(context, AppMotion.medium);

    // `expand`: o herói ocupa a largura toda mesmo com o título mais estreito
    // (senão os anéis seriam cortados antes da borda da tela).
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: _PotRings(topInset: topInset)),
        Padding(
          padding: EdgeInsets.fromLTRB(28, topInset + 18, 28, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Entrance(index: 0, child: _Brand()),
              const Spacer(),
              RevealSize(
                visible: !collapsed,
                child: Padding(
                  padding: const EdgeInsets.only(top: 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Entrance(
                        index: 1,
                        // Sem `ConstrainedBox(maxWidth)` aqui: o
                        // `SliverFillRemaining` mede a altura pelos
                        // intrínsecos, e o `ConstrainedBox` mede o texto na
                        // largura cheia (menos linhas do que de fato quebra).
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Divida a conta sem cobrar ninguém no grupo.',
                            style: AppTypography.display.copyWith(height: 1.12).on(colors.textOnInk),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Entrance(
                        index: 2,
                        child: AnimatedSwitcher(
                          duration: reveal,
                          switchInCurve: AppMotion.standard,
                          switchOutCurve: AppMotion.exit,
                          layoutBuilder: (current, previous) => Stack(
                            alignment: Alignment.topLeft,
                            children: [...previous, ?current],
                          ),
                          child: Text(
                            isLogin
                                ? 'Entre para ver suas panelas e o que falta acertar.'
                                : 'Crie sua conta e comece a dividir as despesas com a turma.',
                            key: ValueKey(isLogin),
                            style: AppTypography.body.copyWith(fontSize: 14.5, height: 1.45).on(_kSoftOnInk),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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

/// Anéis concêntricos no canto do herói: a panela vista de cima. Entram de
/// dentro pra fora uma vez só (com reduzir movimento, já nascem prontos) e
/// ficam parados; o traço é `textOnInk` quase transparente, então nunca
/// compete com o título.
class _PotRings extends StatefulWidget {
  const _PotRings({required this.topInset});

  final double topInset;

  @override
  State<_PotRings> createState() => _PotRingsState();
}

class _PotRingsState extends State<_PotRings> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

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
          painter: _PotRingsPainter(
            progress: _controller,
            topInset: widget.topInset,
            color: context.colors.textOnInk,
          ),
        ),
      ),
    );
  }
}

class _PotRingsPainter extends CustomPainter {
  _PotRingsPainter({required this.progress, required this.topInset, required this.color}) : super(repaint: progress);

  final Animation<double> progress;
  final double topInset;
  final Color color;

  static const _radii = [46.0, 94.0, 142.0, 190.0, 238.0, 286.0];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width - 34, topInset + 78);
    final p = progress.value;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    double ease(double start) => Curves.easeOutCubic.transform(((p - start) / 0.5).clamp(0.0, 1.0));

    // Miolo levemente preenchido: o fundo da panela.
    canvas.drawCircle(center, _radii.first, Paint()..color = color.withValues(alpha: 0.045 * ease(0)));
    for (var i = 0; i < _radii.length; i++) {
      final t = ease(i * 0.08);
      stroke.color = color.withValues(alpha: (0.13 - i * 0.017) * t);
      canvas.drawCircle(center, _radii[i] * (0.9 + 0.1 * t), stroke);
    }
  }

  @override
  bool shouldRepaint(_PotRingsPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.topInset != topInset || oldDelegate.color != color;
}

/// A folha `paper` de cantos arredondados que sobe do rodapé. No escuro
/// `ink` e `paper` quase se confundem: a mesma borda `inkEdge` que separa os
/// headers do conteúdo desenha o arco de cima (no claro ela é transparente).
class _Sheet extends StatelessWidget {
  const _Sheet({required this.bottomPadding, required this.child});

  final double bottomPadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomPaint(
      foregroundPainter: _SheetEdgePainter(colors.inkEdge),
      child: Container(
        decoration: BoxDecoration(
          color: colors.paper,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        ),
        padding: EdgeInsets.fromLTRB(24, 24, 24, bottomPadding),
        child: child,
      ),
    );
  }
}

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

/// Segmentado Entrar | Criar conta (handoff 1g): trilha 48 radius 14, item
/// ativo `surface` que desliza de um lado pro outro.
class _ModeSegmented extends StatelessWidget {
  const _ModeSegmented({required this.isLogin, required this.onChanged});

  final bool isLogin;
  final ValueChanged<_AuthMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        // No escuro o item ativo precisa ser mais claro que a trilha (como
        // nos segmentados do sistema): trilha `surface`, ativo `lineStrong`.
        color: isDark ? colors.surface : _kSegmentTrackLight,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: isLogin ? Alignment.centerLeft : Alignment.centerRight,
              duration: AppMotion.durationOf(context, AppMotion.medium),
              curve: AppMotion.emphasized,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: isDark ? colors.lineStrong : colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    boxShadow: isDark ? null : appCardShadow,
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _Segment(label: 'Entrar', selected: isLogin, onTap: () => onChanged(_AuthMode.login)),
              _Segment(label: 'Criar conta', selected: !isLogin, onTap: () => onChanged(_AuthMode.register)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: AppMotion.durationOf(context, AppMotion.fast),
              curve: AppMotion.standard,
              style: AppTypography.listRowName
                  .copyWith(fontSize: 14, fontWeight: selected ? FontWeight.w600 : FontWeight.w500)
                  .on(selected ? colors.text : colors.textMuted),
              child: Text(label),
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
