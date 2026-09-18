import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/dashboard_models.dart';
import 'dashboard_format.dart';

/// Confirmação antes de "marcar como pago" — deixa explícito que o app vai
/// **gravar um acerto** na panela (uma despesa-transferência, ver
/// `DashboardViewModel.markAsPaid`), não só esconder o cartão. Devolve `true`
/// quando o usuário confirma.
Future<bool?> showConfirmSettlementDialog(
  BuildContext context, {
  required Pendencia pendencia,
  required String grupoNome,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _ConfirmSettlementDialog(pendencia: pendencia, grupoNome: grupoNome),
  );
}

class _ConfirmSettlementDialog extends StatelessWidget {
  const _ConfirmSettlementDialog({required this.pendencia, required this.grupoNome});

  final Pendencia pendencia;
  final String grupoNome;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.receberBg, borderRadius: BorderRadius.circular(11)),
                  child: Icon(LucideIcons.check, size: 17, color: colors.receber),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Marcar como pago',
                    style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Confirmar pagamento de ${formatBrl(pendencia.valor)} para ${pendencia.nome}?',
              style: AppTypography.body.on(colors.text),
            ),
            const SizedBox(height: 6),
            Text(
              'Isso registra um acerto na panela "$grupoNome" — a pendência some daqui e do saldo de vocês dois.',
              style: AppTypography.body.copyWith(fontSize: 12.5).on(colors.textMuted),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancelar',
                    variant: AppButtonVariant.outline,
                    height: 44,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: 'Confirmar',
                    height: 44,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
