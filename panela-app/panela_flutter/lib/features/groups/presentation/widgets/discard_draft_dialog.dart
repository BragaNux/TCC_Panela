import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';

/// "Descartar …?" (M6 do piloto): pergunta antes de fechar um formulário
/// com algo preenchido — usado por "Nova panela" (1h) e "Nova despesa"
/// (1c). Devolve `true` só se a pessoa escolheu descartar.
///
/// Mora em `groups/` porque as duas telas já dependem desta feature e
/// `core/widgets` está fora do escopo deste lote; se um terceiro formulário
/// precisar, vale promover para `core/widgets`.
Future<bool> confirmDiscardDraft(
  BuildContext context, {
  required String title,
  String message = 'O que você preencheu até agora vai ser perdido.',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      return Dialog(
        backgroundColor: colors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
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
                    decoration: BoxDecoration(color: colors.pagarBg, borderRadius: BorderRadius.circular(11)),
                    child: Icon(LucideIcons.trash2, size: 17, color: colors.pagar),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(title, style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(message, style: AppTypography.body.copyWith(fontSize: 13.5).on(colors.textBody)),
              const SizedBox(height: 18),
              // Empilhados (não lado a lado): "Continuar editando" não cabe
              // em meia largura de diálogo num celular estreito.
              AppButton(
                label: 'Continuar editando',
                variant: AppButtonVariant.dark,
                height: 48,
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Descartar',
                variant: AppButtonVariant.dangerSolid,
                height: 48,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
