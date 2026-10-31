import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../push/push_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_haptics.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Tom de uma mensagem de confirmação.
enum SnackTone {
  /// Deu certo (salvou, copiou, enviou). Ícone de check + toque leve.
  success,

  /// Não deu (erro de rede, regra do backend). Ícone de alerta + toque médio.
  error,

  /// Só informa (ex.: "Bruna ainda não cadastrou uma chave Pix").
  info,
}

/// Os avisos do app ("Planejamento salvo", "Convite enviado", erros).
///
/// Aparecem no **topo** da tela, num cartão que desce e some sozinho (autor,
/// 31/10: no rodapé o aviso cobria os botões, ex. o "Salvar planejamento").
/// Arrastar pra cima dispensa. Ícone pelo [SnackTone] antes do texto e o
/// retorno tátil combinando. Uma mensagem nova substitui a que estiver na
/// tela: a resposta do último toque aparece na hora.
///
/// Sem `Overlay` à mão (alguns testes de widget), cai no `SnackBar` comum.
class AppSnackBar {
  const AppSnackBar._();

  static OverlayEntry? _current;
  static GlobalKey<_TopToastState>? _currentKey;

  static void show(
    BuildContext context,
    String message, {
    SnackTone tone = SnackTone.info,
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
  }) {
    final overlay = PushService.instance.navigatorKey.currentState?.overlay ?? Overlay.maybeOf(context, rootOverlay: true);
    _present(overlay, ScaffoldMessenger.maybeOf(context), message, tone, action, duration);
  }

  /// Igual a [show], pra quem guardou o `ScaffoldMessengerState` antes de um
  /// `await` (o `context` pode não existir mais quando a resposta chega).
  static void showOn(
    ScaffoldMessengerState messenger,
    String message, {
    SnackTone tone = SnackTone.info,
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
  }) {
    _present(PushService.instance.navigatorKey.currentState?.overlay, messenger, message, tone, action, duration);
  }

  static void _present(
    OverlayState? overlay,
    ScaffoldMessengerState? messenger,
    String message,
    SnackTone tone,
    SnackBarAction? action,
    Duration duration,
  ) {
    switch (tone) {
      case SnackTone.success:
        AppHaptics.success();
      case SnackTone.error:
        AppHaptics.error();
      case SnackTone.info:
        break;
    }

    if (overlay == null || !overlay.mounted) {
      if (messenger != null && messenger.mounted) _legacy(messenger, message, tone, action, duration);
      return;
    }

    _dismissCurrent(immediately: true);
    final key = GlobalKey<_TopToastState>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopToast(
        key: key,
        message: message,
        tone: tone,
        action: action,
        duration: duration,
        onGone: () {
          if (entry.mounted) entry.remove();
          if (identical(_current, entry)) {
            _current = null;
            _currentKey = null;
          }
        },
      ),
    );
    _current = entry;
    _currentKey = key;
    overlay.insert(entry);
  }

  static void _dismissCurrent({bool immediately = false}) {
    final entry = _current;
    if (entry == null) return;
    _current = null;
    final state = _currentKey?.currentState;
    _currentKey = null;
    if (immediately || state == null) {
      if (entry.mounted) entry.remove();
    } else {
      state.close();
    }
  }

  /// O `SnackBar` de rodapé de antes (sem overlay disponível).
  static void _legacy(
    ScaffoldMessengerState messenger,
    String message,
    SnackTone tone,
    SnackBarAction? action,
    Duration duration,
  ) {
    final context = messenger.context;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onInk = isDark ? colors : AppColors.dark;
    final (IconData icon, Color iconColor) = switch (tone) {
      SnackTone.success => (LucideIcons.circleCheck, onInk.receber),
      SnackTone.error => (LucideIcons.circleAlert, onInk.pagar),
      SnackTone.info => (LucideIcons.info, isDark ? colors.textMuted : colors.mutedOnInk),
    };
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        action: action,
        // Desde o Flutter 3.27 um aviso com botão fica na tela até alguém
        // tocar; aqui todo aviso some no tempo dele.
        persist: false,
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 18, color: iconColor)),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

/// O cartão do topo: entra descendo, fica [duration] e sai subindo.
class _TopToast extends StatefulWidget {
  const _TopToast({
    super.key,
    required this.message,
    required this.tone,
    required this.action,
    required this.duration,
    required this.onGone,
  });

  final String message;
  final SnackTone tone;
  final SnackBarAction? action;
  final Duration duration;
  final VoidCallback onGone;

  @override
  State<_TopToast> createState() => _TopToastState();
}

class _TopToastState extends State<_TopToast> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this, duration: AppMotion.slow);
  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _anim.duration = AppMotion.durationOf(context, AppMotion.slow);
      _anim.forward();
    });
    _timer = Timer(widget.duration, close);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  Future<void> close() async {
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    await _anim.reverse();
    widget.onGone();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (IconData icon, Color fg, Color bg) = switch (widget.tone) {
      SnackTone.success => (LucideIcons.circleCheck, colors.receber, colors.receberBg),
      SnackTone.error => (LucideIcons.circleAlert, colors.pagar, colors.pagarBg),
      SnackTone.info => (LucideIcons.info, colors.textBody, colors.surfaceAlt),
    };
    final curve = CurvedAnimation(parent: _anim, curve: AppMotion.emphasized, reverseCurve: Curves.easeInCubic);
    final top = MediaQuery.paddingOf(context).top + 8;

    return Positioned(
      top: top,
      left: AppSpacing.md,
      right: AppSpacing.md,
      child: FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, -0.6), end: Offset.zero).animate(curve),
          child: Dismissible(
            key: const ValueKey('top-toast'),
            direction: DismissDirection.up,
            onDismissed: (_) {
              _closing = true;
              _timer?.cancel();
              widget.onGone();
            },
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: colors.surface,
                elevation: 0,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.line),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
                        child: Icon(icon, size: 17, color: fg),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.message,
                          style: AppTypography.body.copyWith(fontSize: 13.5, height: 1.35).on(colors.text),
                        ),
                      ),
                      if (widget.action != null) ...[
                        const SizedBox(width: 6),
                        TextButton(
                          onPressed: () {
                            widget.action!.onPressed();
                            close();
                          },
                          child: Text(
                            widget.action!.label,
                            style: AppTypography.listRowName.copyWith(fontSize: 13).on(colors.receber),
                          ),
                        ),
                      ] else
                        const SizedBox(width: 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
