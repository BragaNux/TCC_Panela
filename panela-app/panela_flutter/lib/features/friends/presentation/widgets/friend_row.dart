import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../dashboard/presentation/widgets/dashboard_format.dart';
import '../../data/friend_models.dart';
import 'friend_format.dart';

/// Uma linha de amigo nas seções "CONTAS ABERTAS"/"EM DIA" (1e). Não reusa
/// `ListRow` porque cada seção precisa de um estilo de valor diferente
/// (assinado 15/700 x neutro 13.5/600) e a seção em aberto ganha uma barra
/// de ações inteira sob a linha — mais controle do que `ListRow` expõe hoje.
class FriendRow extends StatelessWidget {
  const FriendRow({super.key, required this.friend, this.onCopiarPix, this.onCobrar, this.onTap});

  final Friend friend;

  /// "Copiar código Pix" — só quando `friend.saldo < 0` (você deve).
  final VoidCallback? onCopiarPix;

  /// Só chamado quando `friend.saldo > 0` (te devem).
  final VoidCallback? onCobrar;

  /// Abre o perfil da pessoa.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final open = friend.contaAberta;
    final voceDeve = friend.saldo < 0;

    final Color avatarBg;
    final Color avatarFg;
    if (!open) {
      avatarBg = colors.surfaceAlt;
      avatarFg = colors.textBody;
    } else if (voceDeve) {
      avatarBg = colors.pagarBg;
      avatarFg = colors.pagar;
    } else {
      avatarBg = colors.receberBg;
      avatarFg = colors.receber;
    }

    final String subtitle;
    final Color subtitleColor;
    if (open) {
      if (friend.temChavePix && voceDeve) {
        // Quem vai pagar vê a chave de destino (encurtada) antes de copiar
        // o código — achado M8 do piloto.
        subtitle = 'Pix: ${shortPixKey(friend.chavePix!, max: 24)}';
        subtitleColor = colors.textMuted;
      } else if (friend.temChavePix) {
        subtitle = '${formatPanelasJuntas(friend.panelasJuntas)} · Pix cadastrado';
        subtitleColor = colors.textMuted;
      } else {
        subtitle = 'Sem chave Pix cadastrada';
        subtitleColor = colors.pagar;
      }
    } else {
      subtitle = formatPanelasJuntas(friend.panelasJuntas);
      subtitleColor = colors.textMuted;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MemberAvatar(
                  userId: friend.id,
                  name: friend.nome,
                  size: 42,
                  radius: 13,
                  backgroundColor: avatarBg,
                  foregroundColor: avatarFg,
                  fontSize: 14,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        friend.nome,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.listRowName.copyWith(fontSize: 14.5).on(colors.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.listRowSub.on(subtitleColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (open)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MoneyText(friend.saldo, size: 15, signed: true, tone: MoneyTone.auto),
                      const SizedBox(height: 2),
                      Text(
                        voceDeve ? 'você deve' : 'te devem',
                        style: AppTypography.listRowTrailingLegend.on(colors.textMuted),
                      ),
                    ],
                  )
                else
                  Text('R\$ 0,00', style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.textMuted)),
              ],
            ),
          ),
        ),
        if (open) ...[
          // Uma ação só: "Ver contas" saiu (levava a um placeholder — achado
          // M5 do piloto; filtrar Panelas por amigo não existe ainda).
          voceDeve
              ? AppButton(label: 'Copiar código Pix', icon: LucideIcons.qrCode, height: 40, onPressed: onCopiarPix)
              : AppButton(
                  label: 'Cobrar',
                  icon: LucideIcons.bellRing,
                  variant: AppButtonVariant.receberTonal,
                  height: 40,
                  onPressed: onCobrar,
                ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
