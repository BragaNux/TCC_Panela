import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_haptics.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../friends/data/friend_models.dart';
import '../viewmodels/create_group_viewmodel.dart';

/// Seção "Quem entra na panela" de `CreateGroupScreen` (1h): título +
/// contador dinâmico e a lista `surface` radius 16 com "Você" fixo no topo
/// (marcado, não clicável, `opacity .65`), uma linha por amigo com checkbox
/// 26 radius 9, e o rodapé "Convidar por e-mail".
class CreateGroupPeopleCard extends StatelessWidget {
  const CreateGroupPeopleCard({
    super.key,
    required this.viewModel,
    required this.currentUserName,
    this.currentUserId,
    required this.onInviteByEmail,
  });

  final CreateGroupViewModel viewModel;
  final String currentUserName;

  /// Pra mostrar a sua foto no "Você" (autor, 31/10: aparecia só a sigla).
  final String? currentUserId;
  final VoidCallback onInviteByEmail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                'Quem entra na panela',
                style: AppTypography.listRowName.copyWith(fontSize: 13).on(colors.text),
              ),
            ),
            Text(
              viewModel.peopleCountLabel,
              style: AppTypography.listRowTrailingLegend.copyWith(fontSize: 11.5).on(colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
          child: Column(
            children: [
              _YouRow(name: currentUserName, userId: currentUserId),
              ..._friendRows(context),
              _InviteRow(onTap: onInviteByEmail),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _friendRows(BuildContext context) {
    final colors = context.colors;

    switch (viewModel.friendsStatus) {
      case LoadStatus.loading:
        // Duas linhas-fantasma no formato das linhas de amigo (avatar +
        // nome/e-mail + checkbox) em vez de um spinner solto.
        return [
          for (var i = 0; i < 2; i++)
            const _Divided(
              child: Skeleton(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      SkeletonBox(width: 40, height: 40, radius: 13),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FractionallySizedBox(widthFactor: 0.5, child: SkeletonBox(height: 13)),
                            SizedBox(height: 7),
                            FractionallySizedBox(widthFactor: 0.7, child: SkeletonBox(height: 10)),
                          ],
                        ),
                      ),
                      SizedBox(width: 12),
                      SkeletonBox(width: 26, height: 26, radius: 9),
                    ],
                  ),
                ),
              ),
            ),
        ];
      case LoadStatus.error:
        return [
          _Divided(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      viewModel.friendsError ?? 'Não foi possível carregar seus amigos.',
                      style: AppTypography.listRowSub.on(colors.pagar),
                    ),
                  ),
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: viewModel.loadFriends,
                    child: Text(
                      'Tentar de novo',
                      style: AppTypography.listRowName.copyWith(fontSize: 12.5).on(colors.receber),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ];
      case LoadStatus.loaded:
        if (viewModel.friends.isEmpty) {
          return [
            _Divided(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Você ainda não tem amigos por aqui. Convide alguém por e-mail e, '
                  'quando a pessoa aceitar, ela aparece nesta lista.',
                  style: AppTypography.listRowSub.copyWith(height: 1.5).on(colors.textMuted),
                ),
              ),
            ),
          ];
        }
        return [
          for (final friend in viewModel.friends)
            _Divided(
              child: _FriendRow(
                friend: friend,
                selected: viewModel.isSelected(friend.id),
                onTap: () => viewModel.toggleFriend(friend.id),
              ),
            ),
        ];
    }
  }
}

/// Separador `divider` no topo — todas as linhas abaixo de "Você" têm um.
class _Divided extends StatelessWidget {
  const _Divided({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.divider))),
      child: child,
    );
  }
}

class _YouRow extends StatelessWidget {
  const _YouRow({required this.name, this.userId});

  final String name;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Opacity(
      opacity: 0.65,
      child: _PersonRow(
        avatar: MemberAvatar(
          userId: userId,
          name: name,
          size: 38,
          radius: 12,
          backgroundColor: colors.receberSolid,
          foregroundColor: Colors.white,
          fontSize: 13,
        ),
        name: 'Você',
        subtitle: 'Organizador',
        checkbox: const _Checkbox(checked: true),
      ),
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.friend, required this.selected, required this.onTap});

  final Friend friend;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: () {
        AppHaptics.selection();
        onTap();
      },
      child: _PersonRow(
        avatar: MemberAvatar(
          userId: friend.id,
          name: friend.nome,
          size: 38,
          radius: 12,
          backgroundColor: colors.surfaceAlt,
          foregroundColor: colors.textBody,
          fontSize: 13,
        ),
        name: friend.nome,
        subtitle: friend.email,
        checkbox: _Checkbox(checked: selected),
      ),
    );
  }
}

/// Linha de 12px vertical: avatar 38 · nome 13.5/600 + sub 11.5 `textMuted`
/// (miolo flexível, com elipse) · checkbox fixo à direita.
class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.avatar,
    required this.name,
    required this.subtitle,
    required this.checkbox,
  });

  final Widget avatar;
  final String name;
  final String subtitle;
  final Widget checkbox;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          avatar,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listRowName.copyWith(fontSize: 13.5, height: 1.3).on(colors.text),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listRowSub.copyWith(height: 1.5).on(colors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          checkbox,
        ],
      ),
    );
  }
}

/// Checkbox 26 radius 9 do handoff: vazio = borda `lineStrong` 1.5px;
/// marcado = fundo `receber` com `check` 15 branco.
class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedContainer(
      duration: AppMotion.durationOf(context, AppMotion.fast),
      curve: AppMotion.standard,
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: checked ? colors.receberSolid : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        border: checked ? null : Border.all(color: colors.lineStrong, width: 1.5),
      ),
      child: checked ? const Icon(LucideIcons.check, size: 15, color: Colors.white) : null,
    );
  }
}

class _InviteRow extends StatelessWidget {
  const _InviteRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return _Divided(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Icon(LucideIcons.userPlus, size: 17, color: colors.receber),
              const SizedBox(width: 10),
              Text(
                'Convidar por e-mail',
                style: AppTypography.listRowName.copyWith(fontSize: 13).on(colors.receber),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
