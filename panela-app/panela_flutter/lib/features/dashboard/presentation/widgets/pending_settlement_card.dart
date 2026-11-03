import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/theme/app_motion.dart';
import '../../data/dashboard_models.dart';
import 'dashboard_format.dart';

/// Um cartão da seção "Resolver agora" (1a): uma pendência entre você e uma
/// pessoa numa panela. Quando **você deve**: "Copiar código Pix" (ou "Pedir a
/// chave" sem Pix cadastrado) + "Já paguei" (marca como pago). Quando
/// **te devem**: "Lembrar".
class PendingSettlementCard extends StatelessWidget {
  const PendingSettlementCard({
    super.key,
    required this.pendencia,
    required this.copied,
    required this.busy,
    this.markPaidDisabledReason,
    required this.onCopyPix,
    required this.onAskPixKey,
    required this.onMarkPaid,
    required this.onRemind,
  });

  final Pendencia pendencia;

  /// Mostra a faixa "Código copiado — marque como pago quando enviar".
  final bool copied;

  /// Acerto sendo gravado — desabilita as ações deste cartão.
  final bool busy;

  /// Quando não dá pra saber em que panela gravar o acerto (nome ambíguo),
  /// o `check` fica esmaecido com este motivo como tooltip; o toque ainda
  /// chama [onMarkPaid] pra quem chamou mostrar um `SnackBar`.
  final String? markPaidDisabledReason;

  final VoidCallback onCopyPix;
  final VoidCallback onAskPixKey;
  final VoidCallback onMarkPaid;
  final VoidCallback onRemind;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final voceDeve = pendencia.voceDeve;
    final tone = voceDeve ? colors.pagar : colors.receber;
    final toneBg = voceDeve ? colors.pagarBg : colors.receberBg;

    final String subtitle;
    final Color subtitleColor;
    if (!voceDeve) {
      subtitle = pendencia.grupoNome;
      subtitleColor = colors.textMuted;
    } else if (pendencia.temChavePix) {
      // A chave de destino aparece (encurtada) antes de copiar — achado M8.
      subtitle = '${pendencia.grupoNome} · Pix: ${shortPixKey(pendencia.chavePix!)}';
      subtitleColor = colors.textMuted;
    } else {
      subtitle = 'Sem chave Pix: cobre na panela';
      subtitleColor = colors.pagar;
    }

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MemberAvatar(
                userId: pendencia.userId,
                name: pendencia.nome,
                size: 40,
                radius: 12,
                fontSize: 14,
                backgroundColor: toneBg,
                foregroundColor: tone,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      voceDeve ? 'Pagar ${pendencia.nome}' : 'Receber de ${pendencia.nome}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowName.copyWith(fontSize: 14, height: 1.3).on(colors.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metaSmall.copyWith(fontSize: 12).on(subtitleColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              MoneyText(pendencia.valor, size: 17, tone: voceDeve ? MoneyTone.pagar : MoneyTone.receber),
            ],
          ),
          const SizedBox(height: 13),
          if (voceDeve)
            Row(
              children: [
                Expanded(
                  child: pendencia.temChavePix
                      ? AppButton(
                          label: 'Copiar código Pix',
                          icon: LucideIcons.qrCode,
                          height: 44,
                          onPressed: busy ? null : onCopyPix,
                        )
                      : AppButton(
                          label: 'Pedir a chave',
                          icon: LucideIcons.bellRing,
                          variant: AppButtonVariant.outline,
                          height: 44,
                          onPressed: busy ? null : onAskPixKey,
                        ),
                ),
                const SizedBox(width: 8),
                _PaidButton(
                  busy: busy,
                  disabledReason: markPaidDisabledReason,
                  onTap: busy ? null : onMarkPaid,
                ),
              ],
            )
          else
            AppButton(
              label: 'Lembrar',
              icon: LucideIcons.bellRing,
              variant: AppButtonVariant.receberTonal,
              height: 44,
              onPressed: onRemind,
            ),
          // A faixa "Código copiado" abre com altura e fade (não empurra o
          // resto do Início de uma vez).
          AnimatedSize(
            duration: AppMotion.durationOf(context, AppMotion.medium),
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: !(copied && voceDeve)
                ? const SizedBox(width: double.infinity)
                : GrowIn(
                    value: 1,
                    builder: (context, t) => Opacity(
                      opacity: t.clamp(0.0, 1.0),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(color: colors.receberBg, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Icon(LucideIcons.checkCircle2, size: 15, color: colors.receber),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Código copiado. Toque em "Já paguei" quando enviar',
                      style: AppTypography.listRowName.copyWith(fontSize: 12.5).on(colors.receber),
                    ),
                  ),
                ],
              ),
            ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// "Já paguei" (HE02: antes era um ✓ solto, sem rótulo, colado no botão
/// primário) — outline 44 com texto, abre a confirmação do acerto.
class _PaidButton extends StatelessWidget {
  const _PaidButton({required this.busy, required this.disabledReason, required this.onTap});

  final bool busy;
  final String? disabledReason;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dimmed = disabledReason != null;
    final button = Opacity(
      opacity: dimmed ? 0.45 : 1,
      child: AppButton(
        label: 'Já paguei',
        variant: AppButtonVariant.outline,
        height: 44,
        expand: false,
        loading: busy,
        // Desabilitado "por motivo" ainda recebe o toque, pra quem chamou
        // explicar num SnackBar.
        onPressed: onTap,
      ),
    );
    if (disabledReason == null) return button;
    return Tooltip(message: disabledReason, child: button);
  }
}

/// Estado vazio de "Resolver agora": nada pendente.
class NothingToSettleCard extends StatelessWidget {
  const NothingToSettleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DashedBorder(
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Icon(LucideIcons.checkCircle2, size: 18, color: colors.receber),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Nada pra resolver, tudo em dia',
                style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.textBody),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
