import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../dashboard/presentation/widgets/dashboard_format.dart';
import '../../data/friend_models.dart';
import '../viewmodels/friends_viewmodel.dart';
import '../widgets/friend_format.dart';
import '../widgets/friend_row.dart';
import '../widgets/pending_invites_card.dart';
import '../../../people/presentation/person_sheet.dart';
import '../widgets/send_invite_dialog.dart';
import '../../../../core/widgets/tap_to_edit.dart';

/// Cor "sobre `inkAlt`" fixa do handoff (`#82857a`) usada pela barra de
/// busca — a barra fica dentro da faixa `ink` (sempre escura, não muda com
/// light/dark), mesmo padrão de `ScreenHeader._HeaderIconButton`.
const _mutedOnDarkBar = Color(0xFF82857A);

/// Aba "Amigos" (1e): saldo acumulado por amigo, convites pendentes no
/// topo, busca local por nome/e-mail.
///
/// Espera um `FriendsViewModel` provido acima — é o `RootShell` quem cria e
/// mantém (e manda recarregar quando a aba ganha foco), como faz com as
/// outras abas.
class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _FriendsBody();
}

class _FriendsBody extends StatefulWidget {
  const _FriendsBody();

  @override
  State<_FriendsBody> createState() => _FriendsBodyState();
}

class _FriendsBodyState extends State<_FriendsBody> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openInviteDialog(FriendsViewModel viewModel) async {
    final sent = await showSendInviteDialog(
      context,
      onSend: (email) async {
        final ok = await viewModel.sendInvite(email);
        return ok ? null : (viewModel.inviteError ?? 'Não foi possível enviar o convite.');
      },
    );
    if (!mounted || sent == null) return;
    if (sent == InviteOutcome.accepted) {
      viewModel.refresh();
      AppSnackBar.show(context, 'Convite aceito. Vocês já são amigos.', tone: SnackTone.success);
    } else {
      AppSnackBar.show(
        context,
        'Convite enviado. Assim que for aceito, a pessoa aparece aqui.',
        tone: SnackTone.success,
      );
    }
  }

  Future<void> _openPerson(FriendsViewModel viewModel, Friend friend) async {
    final changed = await showPersonSheet(context, userId: friend.id, name: friend.nome);
    if (changed == true) viewModel.refresh();
  }

  /// "Copiar código Pix" — mesma ação do Início: BR Code copia-e-cola com a
  /// chave do amigo e o valor que você deve a ele (achado M8 do piloto: aqui
  /// era "Pagar com Pix" e só copiava a chave).
  Future<void> _copiarCodigoPix(Friend friend) async {
    final code = pixCodeForFriend(friend);
    if (code == null) {
      AppSnackBar.show(context, '${friend.nome} ainda não cadastrou uma chave Pix.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    AppSnackBar.show(
      context,
      pixCopiedMessage(nome: friend.nome, valor: friend.saldo.abs(), chave: friend.chavePix!),
      tone: SnackTone.success,
    );
  }

  /// "Cobrar" copia um lembrete pronto com a sua chave Pix (ver
  /// `reminderMessage`): o app não manda mensagem por conta própria.
  Future<void> _cobrar(Friend friend) async {
    final minhaChave = context.read<AuthViewModel>().user?.chavePix;
    await Clipboard.setData(
      ClipboardData(
        text: reminderMessage(nome: friend.nome, valor: friend.saldo.abs(), minhaChavePix: minhaChave),
      ),
    );
    if (!mounted) return;
    AppSnackBar.show(
      context,
      'Lembrete copiado. Cole na conversa com ${firstName(friend.nome)}.',
      tone: SnackTone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final viewModel = context.watch<FriendsViewModel>();

    final peopleLabel = viewModel.totalCount == 1 ? '1 pessoa' : '${viewModel.totalCount} pessoas';
    final subtitle = '$peopleLabel · ${viewModel.openAccountsCount} com conta aberta';

    return Scaffold(
      backgroundColor: colors.paper,
      body: InkHeaderLayout(
        header: ScreenHeader(
          title: 'Amigos',
          subtitle: subtitle,
          trailing: _InviteButton(onTap: () => _openInviteDialog(viewModel)),
          bottom: _SearchBar(controller: _searchController, onChanged: viewModel.setSearchQuery),
        ),
        body: _buildBody(context, viewModel),
      ),
    );
  }

  Widget _buildBody(BuildContext context, FriendsViewModel viewModel) {
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      return const SkeletonList(count: 4, header: SkeletonBox(width: 110, height: 11), card: SkeletonCard(lines: 2));
    }

    if (viewModel.status == LoadStatus.error) {
      return Center(
        child: EmptyState(
          icon: LucideIcons.usersRound,
          error: true,
          message: viewModel.errorMessage ?? 'Não foi possível carregar seus amigos.',
          actionLabel: 'Tentar de novo',
          actionIcon: LucideIcons.rotateCw,
          onAction: viewModel.refresh,
        ),
      );
    }

    if (viewModel.friends.isEmpty && viewModel.pendingRequests.isEmpty) {
      return Center(
        child: EmptyState(
          icon: LucideIcons.usersRound,
          title: 'Você ainda não tem amigos por aqui.',
          message: 'Toque no botão acima para convidar alguém.',
          actionLabel: 'Adicionar amigo',
          actionIcon: LucideIcons.userPlus,
          onAction: () => _openInviteDialog(viewModel),
        ),
      );
    }

    final open = viewModel.openFriends;
    final settled = viewModel.settledFriends;
    final noMatches = open.isEmpty && settled.isEmpty;

    return EntranceGroup(
      child: RefreshIndicator(
        color: colors.receber,
        onRefresh: viewModel.refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 18, AppSpacing.lg, AppSpacing.lg),
          children: [
            if (viewModel.actionError != null) ...[
              Text(viewModel.actionError!, style: AppTypography.listRowSub.on(colors.pagar)),
              const SizedBox(height: 12),
            ],
            if (viewModel.justAcceptedName != null) ...[
              _AcceptedBanner(name: viewModel.justAcceptedName!),
              const SizedBox(height: 18),
            ],
            if (viewModel.pendingRequests.isNotEmpty) ...[
              Entrance(
                index: 0,
                child: PendingInvitesCard(
                  requests: viewModel.pendingRequests,
                  onAccept: viewModel.acceptRequest,
                  onReject: viewModel.rejectRequest,
                ),
              ),
              const SizedBox(height: 18),
            ],
            if (noMatches)
              const EmptyState(icon: LucideIcons.searchX, message: 'Nenhum amigo encontrado para essa busca.'),
            if (open.isNotEmpty) ...[
              Text('CONTAS ABERTAS', style: AppTypography.label.on(colors.textMuted)),
              const SizedBox(height: 10),
              Entrance(
                index: 1,
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                  child: Column(
                    children: [
                      for (var i = 0; i < open.length; i++)
                        Container(
                          decoration: i == 0
                              ? null
                              : BoxDecoration(
                                  border: Border(top: BorderSide(color: colors.divider)),
                                ),
                          child: FriendRow(
                            friend: open[i],
                            onCopiarPix: () => _copiarCodigoPix(open[i]),
                            onCobrar: () => _cobrar(open[i]),
                            onTap: () => _openPerson(viewModel, open[i]),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            if (settled.isNotEmpty) ...[
              Text('EM DIA', style: AppTypography.label.on(colors.textMuted)),
              const SizedBox(height: 10),
              Entrance(
                index: 2,
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                  child: Column(
                    children: [
                      for (var i = 0; i < settled.length; i++)
                        Container(
                          decoration: i == 0
                              ? null
                              : BoxDecoration(
                                  border: Border(top: BorderSide(color: colors.divider)),
                                ),
                          child: FriendRow(friend: settled[i], onTap: () => _openPerson(viewModel, settled[i])),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InviteButton extends StatelessWidget {
  const _InviteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: 'Adicionar amigo',
      child: SizedBox(
        width: 44,
        height: 44,
        child: Material(
          color: colors.receberSolid,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Icon(LucideIcons.userPlus, size: 20, color: colors.textOnInk),
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TapToEdit(
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: colors.inkAlt, borderRadius: BorderRadius.circular(AppRadius.input)),
        child: Row(
          children: [
            const Icon(LucideIcons.search, size: 17, color: _mutedOnDarkBar),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: AppTypography.input.copyWith(fontSize: 14).on(colors.textOnInk),
                cursorColor: colors.receber,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  hintText: 'Buscar por nome ou e-mail',
                  hintStyle: AppTypography.input.copyWith(fontSize: 14).on(_mutedOnDarkBar),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AcceptedBanner extends StatelessWidget {
  const _AcceptedBanner({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: colors.receberBg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(LucideIcons.checkCircle2, size: 16, color: colors.receber),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$name agora está na sua lista',
              style: AppTypography.listRowName.copyWith(fontSize: 12.5).on(colors.receber),
            ),
          ),
        ],
      ),
    );
  }
}
