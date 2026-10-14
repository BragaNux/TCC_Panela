import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/pix_key.dart';

/// Cartão Pix da tela Perfil (1f) — "a chave Pix é o que faz o app
/// funcionar; ela vira o primeiro cartão". Borda `#cfe0d6` derivada de
/// `colors.receber` com baixa opacidade (mesmo padrão de
/// `pending_invites_card.dart` em Amigos, não é um token fixo de
/// `AppColors`).
class PixCard extends StatelessWidget {
  const PixCard({super.key, required this.chavePix, required this.onEdit});

  final String? chavePix;
  final VoidCallback onEdit;

  bool get _temChave => chavePix != null && chavePix!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.receber.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.qrCode, size: 16, color: colors.receber),
              const SizedBox(width: 8),
              Text('SUA CHAVE PIX', style: AppTypography.label.on(colors.receber)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _temChave ? displayPixKey(chavePix!) : 'Nenhuma chave cadastrada',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _temChave ? colors.text : colors.pagar,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _temChave
                          ? 'É por aqui que seus amigos te pagam'
                          : 'Sem ela, ninguém consegue copiar um código Pix pra te pagar.',
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                  ],
                ),
              ),
              if (_temChave) ...[
                const SizedBox(width: 10),
                Tooltip(
                  message: _temChave ? 'Editar chave Pix' : 'Cadastrar chave Pix',
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Material(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(13),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(13),
                        onTap: onEdit,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: colors.lineStrong),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(LucideIcons.pencil, size: 16, color: colors.textBody),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          // Sem chave, a ação vira o botão principal do cartão: era só um
          // lápis de 44 ao lado de um aviso vermelho, e é a chave que faz o
          // app funcionar (handoff 1f).
          if (!_temChave) ...[
            const SizedBox(height: 14),
            AppButton(
              label: 'Cadastrar chave Pix',
              icon: LucideIcons.keyRound,
              height: AppSpacing.minTouchTarget,
              onPressed: onEdit,
            ),
          ],
          // Só faz sentido dizer quem vê a chave quando há chave (achado do
          // piloto: aparecia com check verde mesmo sem chave cadastrada).
          if (_temChave) ...[
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(color: colors.receberBg, borderRadius: BorderRadius.circular(11)),
              child: Row(
                children: [
                  Icon(LucideIcons.checkCircle2, size: 15, color: colors.receber),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Visível para os membros das suas panelas',
                      style: AppTypography.listRowSub
                          .copyWith(fontSize: 12, fontWeight: FontWeight.w600)
                          .on(colors.receber),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
