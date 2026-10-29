import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/root_shell.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../groups/presentation/screens/group_detail_screen.dart';
import '../../../groups/presentation/viewmodels/groups_list_viewmodel.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../data/dashboard_models.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../widgets/confirm_settlement_dialog.dart';
import '../widgets/dashboard_format.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/open_group_card.dart';
import '../widgets/pending_settlement_card.dart';

/// Aba "Saldo" / Início (1a): responder em 1 segundo "quanto eu devo e o que
/// faço agora" — herói do saldo consolidado, "Resolver agora" (uma ação por
/// pendência) e as panelas abertas mais recentes.
///
/// Espera um `DashboardViewModel` provido acima (é `RootShell` quem cria e
/// mantém, como faz com `GroupsListViewModel`) — assim a rota modal "Nova
/// panela" e a troca de aba conseguem pedir `refresh()`.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onViewAllGroups});

  /// "ver todas" → troca pra aba Panelas (o shell é quem sabe trocar de aba).
  final VoidCallback onViewAllGroups;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  void _snack(String message, {SnackTone tone = SnackTone.info}) {
    AppSnackBar.show(context, message, tone: tone);
  }

  /// Sino → "Novidades" (1i). Ao voltar, recarrega o Início de qualquer
  /// jeito (o ponto do sino some depois de marcar como lidas); se a tela
  /// devolveu `true` (aceitou convite de panela), a aba Panelas também
  /// precisa saber da panela nova — o viewmodel dela mora no `RootShell`.
  Future<void> _openNotifications(DashboardViewModel viewModel) async {
    final groupsChanged = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
    if (!mounted) return;
    viewModel.refresh();
    if (groupsChanged == true) context.read<GroupsListViewModel>().refresh();
  }

  Future<void> _openGroup(DashboardViewModel viewModel, String groupId) async {
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: groupId)));
    // Qualquer coisa pode ter mudado lá dentro (despesa nova, acerto,
    // panela encerrada) — recarrega sem piscar.
    if (mounted) viewModel.refresh();
  }

  Future<void> _copyPix(DashboardViewModel viewModel, Pendencia pendencia) async {
    final code = viewModel.pixCodeFor(pendencia);
    if (code == null) {
      _snack('${pendencia.nome} ainda não cadastrou uma chave Pix.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    viewModel.markCopied(pendencia);
    _snack(
      pixCopiedMessage(nome: pendencia.nome, valor: pendencia.valor, chave: pendencia.chavePix!),
      tone: SnackTone.success,
    );
  }

  /// Copia um pedido de chave Pix pronto (ver `askPixKeyMessage`).
  Future<void> _askPixKey(Pendencia pendencia) async {
    await Clipboard.setData(ClipboardData(text: askPixKeyMessage(nome: pendencia.nome)));
    if (!mounted) return;
    _snack('Pedido copiado. Cole na conversa com ${firstName(pendencia.nome)}.', tone: SnackTone.success);
  }

  /// Copia um lembrete pronto, com a sua chave Pix (ver `reminderMessage`).
  Future<void> _remind(Pendencia pendencia) async {
    final minhaChave = context.read<AuthViewModel>().user?.chavePix;
    await Clipboard.setData(
      ClipboardData(
        text: reminderMessage(
          nome: pendencia.nome,
          valor: pendencia.valor,
          grupoNome: pendencia.grupoNome,
          minhaChavePix: minhaChave,
        ),
      ),
    );
    if (!mounted) return;
    _snack('Lembrete copiado. Cole na conversa com ${firstName(pendencia.nome)}.', tone: SnackTone.success);
  }

  Future<void> _markPaid(DashboardViewModel viewModel, Pendencia pendencia) async {
    final resolution = viewModel.resolveGroupFor(pendencia);
    switch (resolution.status) {
      case GroupResolutionStatus.ambiguous:
        _snack(
          tone: SnackTone.error,
          'Panela ambígua: você tem mais de uma "${pendencia.grupoNome}". Registre o acerto por dentro da panela certa.',
        );
        return;
      case GroupResolutionStatus.notFound:
        _snack('Não achei a panela "${pendencia.grupoNome}" na sua lista.', tone: SnackTone.error);
        return;
      case GroupResolutionStatus.found:
        break;
    }

    final confirmed = await showConfirmSettlementDialog(
      context,
      pendencia: pendencia,
      grupoNome: resolution.group!.nome,
    );
    if (confirmed != true || !mounted) return;

    final pagadorNome = context.read<AuthViewModel>().user?.nome ?? 'Você';
    final error = await viewModel.markAsPaid(pendencia, pagadorNome: pagadorNome);
    if (!mounted) return;
    if (error != null) {
      _snack(error, tone: SnackTone.error);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    AppSnackBar.showOn(
      messenger,
      'Pagamento registrado. ${pendencia.nome} já vê o acerto na panela.',
      tone: SnackTone.success,
      duration: const Duration(seconds: 6),
      action: viewModel.lastSettlementExpenseId == null
          ? null
          : SnackBarAction(
              label: 'Desfazer',
              onPressed: () async {
                final undoError = await viewModel.undoLastSettlement();
                AppSnackBar.showOn(
                  messenger,
                  undoError ?? 'Pagamento desfeito.',
                  tone: undoError == null ? SnackTone.info : SnackTone.error,
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final viewModel = context.watch<DashboardViewModel>();
    final user = context.watch<AuthViewModel>().user;
    final loaded = viewModel.status == LoadStatus.loaded;

    return Scaffold(
      backgroundColor: colors.paper,
      body: InkHeaderLayout(
        header: DashboardHeader(
          userName: user?.nome ?? '',
          userId: user?.id ?? '',
          onProfile: () => RootShell.tabRequest.value = RootShell.profileTab,
          summary: loaded ? viewModel.summary : null,
          saldoPhrase: viewModel.saldoPhrase,
          hasUnread: viewModel.hasUnread,
          onBell: () => _openNotifications(viewModel),
        ),
        body: _buildBody(context, viewModel),
      ),
    );
  }

  Widget _buildBody(BuildContext context, DashboardViewModel viewModel) {
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      return const SkeletonList(
        count: 3,
        header: SkeletonBox(width: 120, height: 15),
        card: SkeletonCard(footer: true),
      );
    }

    if (viewModel.status == LoadStatus.error) {
      return Center(
        child: EmptyState(
          icon: LucideIcons.walletMinimal,
          error: true,
          message: viewModel.errorMessage ?? 'Não foi possível carregar seu saldo.',
          actionLabel: 'Tentar de novo',
          actionIcon: LucideIcons.rotateCw,
          onAction: viewModel.refresh,
        ),
      );
    }

    final pendencias = viewModel.pendencias;
    final open = viewModel.openGroups;

    return EntranceGroup(
      child: RefreshIndicator(
        color: colors.receber,
        onRefresh: viewModel.refresh,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (viewModel.errorMessage != null) ...[
              // Erro de um refresh silencioso: mantém o dado antigo na tela e
              // só avisa (o erro "cheio" acima é pra quando não há nada).
              Text(viewModel.errorMessage!, style: AppTypography.listRowSub.on(colors.pagar)),
              const SizedBox(height: 12),
            ],
            _SectionTitle(
              title: 'Resolver agora',
              trailing: Text(
                viewModel.pendenciasCountLabel,
                style: AppTypography.metaSmall.copyWith(fontSize: 12, fontWeight: FontWeight.w500).on(colors.textMuted),
              ),
            ),
            const SizedBox(height: 12),
            if (pendencias.isEmpty)
              const Entrance(index: 0, child: NothingToSettleCard())
            else
              for (var i = 0; i < pendencias.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                Entrance(
                  index: i,
                  child: PendingSettlementCard(
                    pendencia: pendencias[i],
                    copied: viewModel.copiedFor.contains(pendencias[i].key),
                    busy: viewModel.settlingKey == pendencias[i].key,
                    markPaidDisabledReason:
                        pendencias[i].voceDeve &&
                            viewModel.resolveGroupFor(pendencias[i]).status == GroupResolutionStatus.ambiguous
                        ? 'Panela ambígua. Registre o acerto por dentro da panela certa'
                        : null,
                    onCopyPix: () => _copyPix(viewModel, pendencias[i]),
                    onAskPixKey: () => _askPixKey(pendencias[i]),
                    onMarkPaid: () => _markPaid(viewModel, pendencias[i]),
                    onRemind: () => _remind(pendencias[i]),
                  ),
                ),
              ],
            // O link tem 44 de altura (alvo de toque); os 12 px que ele cresce
            // acima e abaixo do texto saem dos espaçamentos da seção.
            const SizedBox(height: 8),
            _SectionTitle(
              title: 'Panelas abertas',
              trailing: InkWell(
                onTap: widget.onViewAllGroups,
                borderRadius: BorderRadius.circular(AppRadius.chip),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                  child: Text(
                    'ver todas',
                    style: AppTypography.metaSmall
                        .copyWith(fontSize: 12, fontWeight: FontWeight.w500)
                        .on(colors.receber),
                  ),
                ),
              ),
            ),
            if (open.isEmpty)
              const Entrance(
                index: 1,
                child: EmptyState(
                  icon: LucideIcons.cookingPot,
                  message: 'Nenhuma panela aberta. Toque no "+" pra abrir uma.',
                ),
              )
            else
              for (var i = 0; i < open.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                Entrance(
                  index: pendencias.length + i,
                  child: OpenGroupCard(summary: open[i], onTap: () => _openGroup(viewModel, open[i].group.id)),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.trailing});

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.listRowName.copyWith(fontSize: 15, letterSpacing: -0.15).on(colors.text),
          ),
        ),
        trailing,
      ],
    );
  }
}
