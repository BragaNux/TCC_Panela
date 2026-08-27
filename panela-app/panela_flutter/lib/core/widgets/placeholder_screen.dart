import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'screen_header.dart';

/// Tela genérica de "ainda não implementada" usada pelos placeholders de
/// cada feature enquanto as 9 telas reais não são construídas (etapas 4+
/// da ordem sugerida no handoff). Cada aba/rota real vira uma tela própria
/// quando chegar a sua vez — este widget só sustenta a navegação.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = LucideIcons.hammer,
    this.onBack,
    this.backIcon = LucideIcons.arrowLeft,
    this.trailing,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onBack;
  final IconData backIcon;
  final Widget? trailing;

  /// Conteúdo extra abaixo da mensagem de placeholder (ex: link pro style
  /// guide de desenvolvimento).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ScreenHeader(
              title: title,
              subtitle: subtitle,
              onBack: onBack,
              backIcon: backIcon,
              trailing: trailing,
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 28, color: colors.textMuted),
                    const SizedBox(height: 10),
                    Text('Tela ainda não implementada', style: AppTypography.body.on(colors.textMuted)),
                    if (footer != null) ...[
                      const SizedBox(height: 20),
                      footer!,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
