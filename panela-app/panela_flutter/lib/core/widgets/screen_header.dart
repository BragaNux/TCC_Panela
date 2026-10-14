import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'ink_icon_button.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// A faixa `ink` no topo de (quase) toda tela — substitui os antigos
/// headers com `LinearGradient`. Uma tela normal só precisa de [title] e
/// [onBack]; o herói de saldo, as abas da panela e a busca de Amigos
/// entram via [bottom].
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backIcon = LucideIcons.arrowLeft,
    this.trailing,
    this.bottom,
  });

  final String title;
  final String? subtitle;

  /// Se nulo, nenhum botão de voltar é exibido (ex: tabs raiz).
  final VoidCallback? onBack;

  /// Handoff: telas empilhadas normais usam seta; telas modais (fechar,
  /// nova despesa/panela) usam `x` — passe `LucideIcons.x`.
  final IconData backIcon;

  /// Ação/ícone à direita do título (ex: sino de notificação, menu "...").
  final Widget? trailing;

  /// Conteúdo extra abaixo da linha de título (herói de saldo, abas, busca).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      decoration: colors.inkHeader,
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, topInset + 12, AppSpacing.lg, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (onBack != null) ...[
                // "x" é fechar (telas modais); qualquer outro ícone, voltar.
                InkIconButton(
                  icon: backIcon,
                  tooltip: backIcon == LucideIcons.x ? 'Fechar' : 'Voltar',
                  onPressed: onBack,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.screenTitle.on(colors.textOnInk),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.screenSubtitle.on(colors.mutedOnInk),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                trailing!,
              ],
            ],
          ),
          if (bottom != null) ...[
            const SizedBox(height: 18),
            bottom!,
          ],
        ],
      ),
    );
  }
}

