import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/utils/pix_key.dart';
import '../../../people/presentation/person_sheet.dart';
import '../../data/group_models.dart';
import '../viewmodels/group_detail_viewmodel.dart';
import 'invite_to_group_sheet.dart';

/// Aba "Pessoas" de `GroupDetailScreen` (1b): saldo de cada membro ativo e,
/// abaixo, os convites ainda pendentes (selo "Convite pendente", sem saldo —
/// A3 do piloto: quem criava a panela com convidados achava que eles tinham
/// se perdido).
///
/// "Convidar pessoas" (autor, 31/10) chama amigos que ainda não estão na
/// panela; tocar em alguém abre o perfil da pessoa.
class GroupPeopleTab extends StatelessWidget {
  const GroupPeopleTab({super.key, required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final members = viewModel.members;
    final pending = viewModel.pendingMembers;

    final open = !(viewModel.group?.finalizado ?? true);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (open) ...[
          Entrance(index: 0, child: _InviteButton(onTap: () => _invite(context))),
          const SizedBox(height: 14),
        ],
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
          Entrance(
            index: 0,
            child: _RowsCard(
              children: [
                for (final m in members)
                  _MemberRow(
                    viewModel: viewModel,
                    member: m,
                    onTap: m.userId == viewModel.currentUserId ? null : () => _openPerson(context, m),
                  ),
              ],
            ),
          ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              pending.length == 1 ? 'CONVITE PENDENTE' : 'CONVITES PENDENTES',
              style: AppTypography.heroLabel.on(colors.textMuted),
            ),
          ),
          Entrance(
            index: 1,
            child: _RowsCard(
              children: [for (final m in pending) _PendingRow(member: m, onTap: () => _openPerson(context, m))],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(
              'Quem foi convidado entra na divisão quando aceitar o convite.',
              style: AppTypography.body.copyWith(fontSize: 12).on(colors.textMuted),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _invite(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final n = await showInviteToGroupSheet(
      context,
      alreadyIn: viewModel.memberAndInvitedIds,
      onInvite: viewModel.inviteMembers,
    );
    if (n == null || n == 0) return;
    AppSnackBar.showOn(
      messenger,
      n == 1
          ? 'Convite enviado. A pessoa entra quando aceitar.'
          : '$n convites enviados. Cada um entra quando aceitar.',
      tone: SnackTone.success,
    );
  }

  Future<void> _openPerson(BuildContext context, GroupMember m) async {
    await showPersonSheet(context, userId: m.userId, name: m.nome);
  }
}

/// Atalho no topo da aba: chama amigos que ainda não estão na panela.
class _InviteButton extends StatelessWidget {
  const _InviteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.receberBg, borderRadius: BorderRadius.circular(12)),
                child: Icon(LucideIcons.userPlus, size: 18, color: colors.receber),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Convidar pessoas', style: AppTypography.listRowName.on(colors.text)),
                    Text('Chame amigos que ainda não estão aqui', style: AppTypography.listRowSub.on(colors.textMuted)),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 18, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++)
            Container(
              decoration: i == 0
                  ? null
                  : BoxDecoration(
                      border: Border(top: BorderSide(color: colors.divider)),
                    ),
              child: children[i],
            ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.viewModel, required this.member, this.onTap});

  final GroupDetailViewModel viewModel;
  final GroupMember member;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isYou = member.userId == viewModel.currentUserId;
    final saldo = viewModel.balances[member.userId] ?? 0;

    late final String subtitle;
    late final Color subtitleColor;
    if (member.temChavePix) {
      subtitle = isYou ? 'Pix: ${displayPixKey(member.chavePix!)}' : 'Pix cadastrado';
      // HE14: ter chave é informação neutra, não "a receber".
      subtitleColor = colors.textMuted;
    } else {
      subtitle = 'Sem chave Pix';
      subtitleColor = colors.pagar;
    }

    return ListRow(
      leading: MemberAvatar(
        userId: member.userId,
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
      onTap: onTap,
    );
  }
}

/// Convidado que ainda não aceitou: avatar esmaecido, e-mail como subtítulo
/// e o selo neutro "Convite pendente" no lugar do saldo.
class _PendingRow extends StatelessWidget {
  const _PendingRow({required this.member, required this.onTap});

  final GroupMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Opacity(
              opacity: 0.6,
              child: MemberAvatar(
                userId: member.userId,
                name: member.nome,
                size: 40,
                radius: 13,
                backgroundColor: colors.surfaceAlt,
                foregroundColor: colors.textBody,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    member.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.listRowName.on(colors.textBody),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    member.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.listRowSub.on(colors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const StatusBadge(label: 'Convite pendente', tone: StatusBadgeTone.neutral),
          ],
        ),
      ),
    );
  }
}
