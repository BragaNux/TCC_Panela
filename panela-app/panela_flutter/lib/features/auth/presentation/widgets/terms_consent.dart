import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Aceite dos Termos (cadastro e primeira entrada pelo Google): caixa de 24 (mesmo desenho do app) e o
/// texto com o link que abre o documento. Sem marcar, o envio balança e
/// aparece o motivo embaixo.
class TermsConsent extends StatelessWidget {
  const TermsConsent({
    super.key,
    this.checkKey,
    required this.accepted,
    required this.showError,
    required this.onChanged,
    required this.onOpenTerms,
  });

  final bool accepted;
  final bool showError;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenTerms;

  /// Chave da caixa (pros testes de widget).
  final Key? checkKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = AppTypography.body.copyWith(fontSize: 13.5, height: 1.4, color: colors.textBody);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              checked: accepted,
              label: 'Li e aceito os Termos de Uso e a Política de Privacidade',
              child: InkWell(
                key: checkKey,
                borderRadius: BorderRadius.circular(8),
                onTap: () => onChanged(!accepted),
                child: SizedBox(
                  width: AppSpacing.minTouchTarget - 8,
                  height: AppSpacing.minTouchTarget - 8,
                  child: Center(
                    child: AnimatedContainer(
                      duration: AppMotion.durationOf(context, AppMotion.fast),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: accepted ? colors.receberSolid : colors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: accepted ? colors.receberSolid : (showError ? colors.pagar : colors.lineStrong),
                          width: 1.5,
                        ),
                      ),
                      child: accepted ? const Icon(LucideIcons.check, size: 15, color: Colors.white) : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Text.rich(
                  TextSpan(
                    style: base,
                    children: [
                      const TextSpan(text: 'Li e aceito os '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: onOpenTerms,
                          child: Text(
                            'Termos de Uso e a Política de Privacidade',
                            style: base.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (showError)
          Padding(
            padding: const EdgeInsets.only(left: 44, top: 2),
            child: Text(
              'Pra criar a conta, aceite os Termos.',
              style: AppTypography.listRowSub.on(colors.pagar),
            ),
          ),
      ],
    );
  }
}
