import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../data/group_models.dart';
import '../viewmodels/group_detail_viewmodel.dart';

/// Aba "Pessoas" de `GroupDetailScreen` (1b): saldo de cada membro + rodapé
/// "Convidar para a panela".
class GroupPeopleTab extends StatelessWidget {
  const GroupPeopleTab({super.key, required this.viewModel, required this.onInvite});

  final GroupDetailViewModel viewModel;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final members = viewModel.members;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (members.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Nenhum membro ativo nesta panela ainda.',
              textAlign: TextAlign.center,
              style: AppTypography.body.on(colors.textMuted),
            ),
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Column(
              children: [
                for (var i = 0; i < members.length; i++)
                  Container(
                    decoration: i == 0
                        ? null
                        : BoxDecoration(border: Border(top: BorderSide(color: colors.divider))),
                    child: _MemberRow(viewModel: viewModel, member: members[i]),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        DashedBorder(
          color: colors.lineStrong,
          radius: 14,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onInvite,
              child: SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.userPlus, size: 17, color: colors.receber),
                    const SizedBox(width: 8),
                    Text(
                      'Convidar para a panela',
                      style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.receber),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.viewModel, required this.member});

  final GroupDetailViewModel viewModel;
  final GroupMember member;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isYou = member.userId == viewModel.currentUserId;
    final saldo = viewModel.balances[member.userId] ?? 0;

    late final String subtitle;
    late final Color subtitleColor;
    if (member.temChavePix) {
      subtitle = isYou ? 'Pix: ${member.chavePix}' : 'Pix cadastrado';
      subtitleColor = colors.receber;
    } else {
      subtitle = 'Sem chave Pix';
      subtitleColor = colors.pagar;
    }

    return ListRow(
      leading: MemberAvatar(
        name: member.nome,
        size: 40,
        radius: 13,
        backgroundColor: isYou ? colors.receberSolid : colors.surfaceAlt,
        foregroundColor: isYou ? Colors.white : colors.textBody,
        fontSize: 14,
      ),
      name: isYou ? 'Você' : member.nome,
      subtitle: subtitle,
      subtitleColor: subtitleColor,
      trailingValue: saldo,
    );
  }
}
