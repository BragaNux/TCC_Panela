import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../dashboard/presentation/widgets/dashboard_format.dart';
import '../../data/friend_models.dart';
import '../viewmodels/friends_viewmodel.dart';
import '../widgets/friend_format.dart';
import '../widgets/friend_row.dart';
import '../widgets/pending_invites_card.dart';
import '../widgets/send_invite_dialog.dart';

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
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Convite enviado com sucesso.')),
      );
    }
  }

  /// "Copiar código Pix" — mesma ação do Início: BR Code copia-e-cola com a
  /// chave do amigo e o valor que você deve a ele (achado M8 do piloto: aqui
  /// era "Pagar com Pix" e só copiava a chave).
  Future<void> _copiarCodigoPix(Friend friend) async {
    final code = pixCodeForFriend(friend);
    if (code == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${friend.nome} ainda não cadastrou uma chave Pix.')),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pixCopiedMessage(nome: friend.nome, valor: friend.saldo.abs(), chave: friend.chavePix!)),
      ),
    );
  }

  void _cobrar(Friend friend) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${friend.nome} foi lembrado(a) da conta em aberto.')),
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
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ScreenHeader(
              title: 'Amigos',
              subtitle: subtitle,
              trailing: _InviteButton(onTap: () => _openInviteDialog(viewModel)),
              bottom: _SearchBar(
                controller: _searchController,
                onChanged: viewModel.setSearchQuery,
              ),
            ),
            Expanded(child: _buildBody(context, viewModel)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, FriendsViewModel viewModel) {
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      return Center(child: CircularProgressIndicator(color: colors.receber));
    }

    if (viewModel.status == LoadStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.usersRound, size: 28, color: colors.textMuted),
              const SizedBox(height: 10),
              Text(
                viewModel.errorMessage ?? 'Não foi possível carregar seus amigos.',
                textAlign: TextAlign.center,
                style: AppTypography.body.on(colors.textMuted),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Tentar de novo',
                variant: AppButtonVariant.outline,
                expand: false,
                height: 44,
                onPressed: viewModel.refresh,
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.friends.isEmpty && viewModel.pendingRequests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.usersRound, size: 28, color: colors.textMuted),
              const SizedBox(height: 10),
              Text(
                'Você ainda não tem amigos por aqui.',
                textAlign: TextAlign.center,
                style: AppTypography.body.on(colors.textMuted),
              ),
              const SizedBox(height: 4),
              Text(
                'Toque no botão acima para convidar alguém.',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(fontSize: 12.5).on(colors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    final open = viewModel.openFriends;
    final settled = viewModel.settledFriends;
    final noMatches = open.isEmpty && settled.isEmpty;

    return RefreshIndicator(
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
            PendingInvitesCard(
              requests: viewModel.pendingRequests,
              onAccept: viewModel.acceptRequest,
              onReject: viewModel.rejectRequest,
            ),
            const SizedBox(height: 18),
          ],
          if (noMatches)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Nenhum amigo encontrado para essa busca.',
                textAlign: TextAlign.center,
                style: AppTypography.body.on(colors.textMuted),
              ),
            ),
          if (open.isNotEmpty) ...[
            Text('CONTAS ABERTAS', style: AppTypography.label.on(colors.textMuted)),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < open.length; i++)
                    Container(
                      decoration: i == 0
                          ? null
                          : BoxDecoration(border: Border(top: BorderSide(color: colors.divider))),
                      child: FriendRow(
                        friend: open[i],
                        onCopiarPix: () => _copiarCodigoPix(open[i]),
                        onCobrar: () => _cobrar(open[i]),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (settled.isNotEmpty) ...[
            Text('EM DIA', style: AppTypography.label.on(colors.textMuted)),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < settled.length; i++)
                    Container(
                      decoration: i == 0
                          ? null
                          : BoxDecoration(border: Border(top: BorderSide(color: colors.divider))),
                      child: FriendRow(friend: settled[i]),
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
    return Container(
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
