import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';
import 'skeleton.dart';

/// Abre uma folha de IA (resumo da panela, sugestões do planejamento): alça,
/// cabeçalho com o ícone `sparkles` em `iaBg`, conteúdo rolável e rodapé fixo
/// com as ações. Antes o resultado aparecia como texto corrido dentro do
/// próprio cartão, espremido no meio da tela; na folha ele ganha espaço,
/// estados claros (pensando, erro, pronto) e ações ao alcance do polegar.
///
/// [body] e [footer] são reconstruídos sempre que [listenable] muda (o
/// viewmodel que faz a chamada à IA).
Future<T?> showAiSheet<T>({
  required BuildContext context,
  required String title,
  required String subtitle,
  required Listenable listenable,
  required WidgetBuilder body,
  Widget? Function(BuildContext context)? footer,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    builder: (sheetContext) => _AiSheet(
      title: title,
      subtitle: subtitle,
      listenable: listenable,
      body: body,
      footer: footer,
    ),
  );
}

class _AiSheet extends StatelessWidget {
  const _AiSheet({
    required this.title,
    required this.subtitle,
    required this.listenable,
    required this.body,
    this.footer,
  });

  final String title;
  final String subtitle;
  final Listenable listenable;
  final WidgetBuilder body;

  /// Nulo (ou devolvendo nulo) = sem rodapé, nem a linha divisória.
  final Widget? Function(BuildContext context)? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    // Teclado aberto (editando um valor sugerido): a folha sobe junto.
    final keyboard = media.viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.88 - keyboard),
        child: ListenableBuilder(
          listenable: listenable,
          builder: (context, _) {
            final footerWidget = footer?.call(context);
            return Column(
              mainAxisSize: MainAxisSize.min,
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 16, 12, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: colors.iaBg, borderRadius: BorderRadius.circular(12)),
                        child: Icon(LucideIcons.sparkles, size: 19, color: colors.ia),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: AppTypography.listRowName.copyWith(fontSize: 17).on(colors.text)),
                            const SizedBox(height: 2),
                            Text(subtitle, style: AppTypography.listRowSub.copyWith(fontSize: 12.5).on(colors.textMuted)),
                          ],
                        ),
                      ),
                      Tooltip(
                        message: 'Fechar',
                        child: IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: Icon(LucideIcons.x, size: 20, color: colors.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 14, AppSpacing.lg, 16),
                    child: AnimatedSwitcher(
                      duration: AppMotion.durationOf(context, AppMotion.medium),
                      switchInCurve: AppMotion.standard,
                      switchOutCurve: AppMotion.exit,
                      layoutBuilder: (current, previous) =>
                          Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
                      child: body(context),
                    ),
                  ),
                ),
                if (footerWidget != null)
                  DecoratedBox(
                    decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.line))),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        12,
                        AppSpacing.lg,
                        12 + (keyboard > 0 ? 0 : media.viewPadding.bottom),
                      ),
                      child: footerWidget,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// "A IA está pensando": o ícone pulsa, uma frase de progresso troca a cada
/// ~1,6 s ([messages], em ordem, parando na última) e linhas-fantasma
/// mostram onde o texto vai aparecer. Com reduzir movimento, fica parado na
/// primeira frase.
class AiThinking extends StatefulWidget {
  const AiThinking({super.key, required this.messages, this.lines = 3});

  final List<String> messages;
  final int lines;

  @override
  State<AiThinking> createState() => _AiThinkingState();
}

class _AiThinkingState extends State<AiThinking> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Timer? _timer;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _pulse.stop();
      _timer?.cancel();
      return;
    }
    if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    _timer ??= Timer.periodic(const Duration(milliseconds: 1600), (_) {
      if (_index < widget.messages.length - 1) setState(() => _index++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      label: widget.messages[_index],
      child: Column(
        key: const ValueKey('ai-thinking'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ScaleTransition(
                scale: Tween<double>(begin: 0.85, end: 1.1).animate(
                  CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                ),
                child: Icon(LucideIcons.sparkles, size: 18, color: colors.ia),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.durationOf(context, AppMotion.medium),
                  layoutBuilder: (current, previous) =>
                      Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
                  child: Text(
                    widget.messages[_index],
                    key: ValueKey(_index),
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w500).on(colors.textBody),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ExcludeSemantics(
            child: Skeleton(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < widget.lines; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: i == widget.lines - 1 ? 0.6 : 1,
                      child: const SkeletonBox(height: 14, radius: 7),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Erro da IA dentro da folha: o que aconteceu e um "Tentar de novo".
class AiSheetError extends StatelessWidget {
  const AiSheetError({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      key: const ValueKey('ai-error'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: colors.pagarBg, borderRadius: BorderRadius.circular(AppRadius.input)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(LucideIcons.circleAlert, size: 16, color: colors.pagar),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message, style: AppTypography.meta.copyWith(height: 1.4).on(colors.pagar))),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppButton(
          label: 'Tentar de novo',
          icon: LucideIcons.refreshCw,
          variant: AppButtonVariant.outline,
          height: AppSpacing.minTouchTarget,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
