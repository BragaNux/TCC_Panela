import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum StatusBadgeTone { receber, pagar, ia, neutral }

/// Chip de status maiúsculo (ex: "ABERTA", "ATIVA", "Sem chave Pix").
/// Handoff: mínimo 11px com `letterSpacing 0.6` — abaixo disso fica
/// ilegível, por isso este widget não aceita um `fontSize` menor.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusBadgeTone.receber,
    this.dot = false,
    this.onDark = false,
  });

  final String label;
  final StatusBadgeTone tone;

  /// Ponto colorido à esquerda do texto (ex: chip "Aberta" no header da panela).
  final bool dot;

  /// Quando o badge fica sobre a faixa `ink` (headers escuros em ambos os
  /// temas), usa a paleta escura fixa do handoff em vez dos tokens de tema
  /// — a faixa `ink` não muda com light/dark.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = onDark ? _onDarkPalette(tone) : _themedPalette(tone, colors);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(9),
        border: palette.border != null ? Border.all(color: palette.border!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: palette.dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(label.toUpperCase(), style: AppTypography.label.copyWith(color: palette.fg)),
        ],
      ),
    );
  }

  _BadgePalette _themedPalette(StatusBadgeTone tone, AppColors colors) {
    switch (tone) {
      case StatusBadgeTone.receber:
        return _BadgePalette(bg: colors.receberBg, fg: colors.receber, dot: colors.receber);
      case StatusBadgeTone.pagar:
        return _BadgePalette(bg: colors.pagarBg, fg: colors.pagar, dot: colors.pagar);
      case StatusBadgeTone.ia:
        return _BadgePalette(bg: colors.iaBg, fg: colors.ia, dot: colors.ia);
      case StatusBadgeTone.neutral:
        return _BadgePalette(bg: colors.surfaceAlt, fg: colors.textMuted, dot: colors.textMuted);
    }
  }

  _BadgePalette _onDarkPalette(StatusBadgeTone tone) {
    switch (tone) {
      case StatusBadgeTone.receber:
        return const _BadgePalette(
          bg: Color(0xFF14251D),
          border: Color(0xFF1F4534),
          fg: Color(0xFF7FC0A3),
          dot: Color(0xFF4EC294),
        );
      case StatusBadgeTone.pagar:
        return const _BadgePalette(
          bg: Color(0xFF2A1D18),
          border: Color(0xFF4A2C20),
          fg: Color(0xFFD8A08B),
          dot: Color(0xFFE0603C),
        );
      case StatusBadgeTone.ia:
        return const _BadgePalette(
          bg: Color(0xFF241F38),
          fg: Color(0xFFA795F0),
          dot: Color(0xFFA795F0),
        );
      case StatusBadgeTone.neutral:
        return const _BadgePalette(
          bg: Color(0xFF26281F),
          fg: Color(0xFFD9D6CB),
          dot: Color(0xFFD9D6CB),
        );
    }
  }
}

class _BadgePalette {
  const _BadgePalette({required this.bg, required this.fg, required this.dot, this.border});

  final Color bg;
  final Color fg;
  final Color dot;
  final Color? border;
}
