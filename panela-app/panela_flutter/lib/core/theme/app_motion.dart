import 'package:flutter/material.dart';

/// Tokens de movimento do Panela: **uma** escala de duração e **uma** família
/// de curvas pra todo o app (transição de rota, troca de aba, toque, entrada
/// de lista, contador de valor, barra que cresce).
///
/// Regras:
/// - Nada no caminho principal passa de [slow] (300 ms). A pessoa nunca
///   espera a animação pra conseguir tocar no próximo botão.
/// - Movimento entra desacelerando ([standard]/[emphasized]) e sai
///   acelerando ([exit]); nada de "quique" ou mola.
/// - **Reduzir movimento** (`MediaQuery.disableAnimations`, ligado pelo
///   "Remover animações" do Android) zera tudo: use [durationOf] (ou
///   [reduced]) em vez de passar a duração crua.
class AppMotion {
  const AppMotion._();

  /// Feedback de toque, troca de cor de chip/checkbox, aba ativa.
  static const fast = Duration(milliseconds: 150);

  /// Troca de aba (fade), entrada de um item de lista, SnackBar.
  static const medium = Duration(milliseconds: 220);

  /// Contador de valor, barra que cresce, rota empilhada.
  static const slow = Duration(milliseconds: 300);

  /// Ida de rota (empilhada ou modal).
  static const page = Duration(milliseconds: 300);

  /// Volta de rota: um pouco mais curta, sair é sempre mais rápido que entrar.
  static const pageReverse = Duration(milliseconds: 250);

  /// Atraso entre um item e o seguinte na entrada escalonada de lista.
  static const staggerStep = Duration(milliseconds: 35);

  /// Só os primeiros N itens escalonam; os demais entram junto com o último
  /// (o atraso total nunca passa de `staggerStep * (N - 1)` = 175 ms).
  static const maxStaggered = 6;

  /// Distância (px) que um item sobe enquanto aparece.
  static const entranceOffset = 10.0;

  /// Escala de um cartão/botão pressionado.
  static const pressedScale = 0.98;

  /// Curva padrão: desacelera suave. Usada em quase tudo.
  static const Curve standard = Curves.easeOutCubic;

  /// Curva "enfática" do Material 3 (emphasized decelerate): chega rápido e
  /// assenta devagar. Rotas e barras que crescem.
  static const Curve emphasized = Cubic(0.05, 0.7, 0.1, 1.0);

  /// Saída (rota voltando, item sumindo).
  static const Curve exit = Curves.easeInCubic;

  /// `true` quando o sistema pede pra reduzir movimento.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], ou zero com reduzir movimento ligado.
  static Duration durationOf(BuildContext context, Duration duration) => reduced(context) ? Duration.zero : duration;
}

/// Transição de rota única do app, registrada no `pageTransitionsTheme` de
/// `AppTheme` (vale pra todo `MaterialPageRoute`, sem mudar as chamadas):
///
/// - **Rota modal** (`fullscreenDialog: true`, ex.: Nova panela, Nova
///   despesa): sobe de baixo, sem mexer na tela de trás (o próprio
///   `MaterialPageRoute` não anima a rota de baixo quando a de cima é
///   `fullscreenDialog`).
/// - **Rota empilhada** (abrir panela, planejamento, novidades): entra da
///   direita com um deslocamento curto + fade; a tela de trás recua um pouco
///   pra esquerda (eixo compartilhado, sem "cortina" da largura toda).
///
/// Com reduzir movimento, troca seca (o conteúdo aparece direto).
class PanelaPageTransitionsBuilder extends PageTransitionsBuilder {
  const PanelaPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.page;

  @override
  Duration get reverseTransitionDuration => AppMotion.pageReverse;

  static final _modalTween = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero);
  static final _pushTween = Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero);
  static final _behindTween = Tween<Offset>(begin: Offset.zero, end: const Offset(-0.05, 0));

  @override
  Widget buildTransitions<T>(
    PageRoute<T>? route,
    BuildContext? context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (context != null && AppMotion.reduced(context)) return child;

    if (route?.fullscreenDialog ?? false) {
      return SlideTransition(
        position: _modalTween.animate(
          CurvedAnimation(parent: animation, curve: AppMotion.emphasized, reverseCurve: AppMotion.exit),
        ),
        child: child,
      );
    }

    final enter = CurvedAnimation(parent: animation, curve: AppMotion.standard, reverseCurve: AppMotion.exit);
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
      reverseCurve: const Interval(0.3, 1, curve: Curves.easeIn),
    );
    final behind = CurvedAnimation(parent: secondaryAnimation, curve: AppMotion.standard, reverseCurve: AppMotion.exit);

    return SlideTransition(
      position: _behindTween.animate(behind),
      child: SlideTransition(
        position: _pushTween.animate(enter),
        child: FadeTransition(opacity: fade, child: child),
      ),
    );
  }
}
