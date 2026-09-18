import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'money_text.dart';

/// A linha padrão de lista do app (amigo, membro, despesa, notificação).
///
/// Regra anti-corte do handoff: [leading] e a coluna de [trailingValue] são
/// de tamanho fixo (nunca encolhem); só o miolo (nome/subtítulo) é
/// flexível — é essa combinação que evita que nome ou valor sejam
/// empurrados para fora da tela em nomes/e-mails longos.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.leading,
    required this.name,
    this.subtitle,
    this.subtitleColor,
    this.trailingValue,
    this.trailingLegend,
    this.trailingTone = MoneyTone.auto,
    this.onTap,
  });

  /// Avatar/ícone de 42×42 (ex: `MemberAvatar`, `CircleAvatar`, ícone de
  /// categoria). Não é redimensionado por este widget.
  final Widget leading;

  final String name;
  final String? subtitle;

  /// Cor do subtítulo (ex: `receber`/`pagar` para "Pix cadastrado"/"Sem
  /// chave Pix" em 1b/1e). Padrão `textMuted`.
  final Color? subtitleColor;

  /// Valor monetário à direita (opcional — nem toda linha tem um).
  final double? trailingValue;

  /// Legenda pequena abaixo do valor (ex: "você deve").
  final String? trailingLegend;

  final MoneyTone trailingTone;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(width: 42, height: 42, child: leading),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.listRowName.on(colors.text),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowSub.on(subtitleColor ?? colors.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingValue != null) ...[
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MoneyText(trailingValue!, size: 15, signed: true, tone: trailingTone),
                  if (trailingLegend != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      trailingLegend!,
                      style: AppTypography.listRowTrailingLegend.on(colors.textMuted),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}
