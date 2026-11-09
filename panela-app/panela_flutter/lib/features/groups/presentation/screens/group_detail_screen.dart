import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/push/live_refresh.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/bottom_bar_safe_area.dart';
import '../../../../core/widgets/ink_icon_button.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../expenses/presentation/screens/add_expense_screen.dart';
import '../../../onboarding/guide/guide.dart';
import '../../../profile/presentation/viewmodels/profile_viewmodel.dart';
import '../../../profile/presentation/widgets/profile_dialogs.dart';
import '../../../planning/presentation/screens/plan_screen.dart';
import '../viewmodels/group_detail_viewmodel.dart';
import '../widgets/group_expenses_tab.dart';
import '../widgets/edit_group_sheet.dart';
import '../widgets/group_header.dart';
import '../widgets/group_people_tab.dart';
import '../widgets/group_plan_tab.dart';
import '../widgets/group_summary_tab.dart';
import '../widgets/invite_to_group_sheet.dart';

/// "Panela aberta" (1b) — de 6 abas (app RN antigo) para 4: Resumo, Despesas,
/// Plano (autor, 09/11), Pessoas. Config/Resumo-PDF/Convidar saíram da barra e viraram
/// menu (⋯) no header, seguindo o handoff — e depois do piloto de
/// usabilidade o menu foi escondido até esses destinos existirem (M5).
class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({super.key, required this.groupId, this.initialTab = summaryTab, this.planOnOpen = false});

  final String groupId;

  /// Abre o passo a passo do planejamento logo que a panela abre ("Abrir e
  /// planejar agora" da Nova panela).
  final bool planOnOpen;

  /// Aba em que a panela abre — a notificação de despesa nova abre em
  /// Despesas, a de "alguém entrou" em Pessoas (ver `NotificationRouter`).
  final int initialTab;

  static const summaryTab = 0;
  static const expensesTab = 1;
  static const planTab = 2;
  static const peopleTab = 3;

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthViewModel>().user!.id;

    return ChangeNotifierProvider(
      create: (_) => GroupDetailViewModel(groupId: groupId, currentUserId: currentUserId),
      child: _GroupDetailBody(initialTab: initialTab, planOnOpen: planOnOpen),
    );
  }
}

class _GroupDetailBody extends StatefulWidget {
  const _GroupDetailBody({required this.initialTab, this.planOnOpen = false});

  final int initialTab;
  final bool planOnOpen;

  @override
  State<_GroupDetailBody> createState() => _GroupDetailBodyState();
}

class _GroupDetailBodyState extends State<_GroupDetailBody> with LiveRefresh {
  late int _tabIndex = widget.initialTab;

  @override
  void initState() {
    super.initState();
    if (widget.planOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openPlan(context, context.read<GroupDetailViewModel>());
      });
    }
  }

  /// Alguém lançou, acertou ou aceitou o convite: a panela aberta acompanha.
  @override
  void onLiveRefresh({required bool fromPush}) => context.read<GroupDetailViewModel>().refresh();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GroupDetailViewModel>();
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      return const GroupDetailSkeleton();
    }

    if (viewModel.status == LoadStatus.error || viewModel.group == null) {
      return Scaffold(
        backgroundColor: colors.paper,
        body: SafeArea(
          child: Center(
            child: EmptyState(
              icon: LucideIcons.cookingPot,
              error: true,
              message: viewModel.errorMessage ?? 'Não foi possível carregar a panela.',
              actionLabel: 'Tentar de novo',
              actionIcon: LucideIcons.rotateCw,
              onAction: viewModel.refresh,
            ),
          ),
        ),
      );
    }

    final group = viewModel.group!;

    return Scaffold(
      backgroundColor: colors.paper,
      body: InkHeaderLayout(
        // Sem `onMore`: o menu ⋯ tinha só "Configurações da panela",
        // "Resumo em PDF" e "Convidar para a panela", os três levando a
        // telas ainda não implementadas (M5 do piloto) — o botão some até
        // existir um destino real. O PDF (`GET /api/reports/group/{id}/
        // pdf`) precisaria de pacote novo pra salvar/abrir arquivo no
        // Android (`share_plus`/`open_filex`), fora deste lote.
        header: GroupHeader(
          viewModel: viewModel,
          tabIndex: _tabIndex,
          onTabChanged: (i) => setState(() => _tabIndex = i),
          onBack: () => Navigator.of(context).maybePop(),
          onEdit: () => _editGroup(viewModel),
        ),
        body: EntranceGroup(
          child: FadeIndexedStack(
            index: _tabIndex,
            children: [
              GroupSummaryTab(
                viewModel: viewModel,
                onOpenPlan: () => _openPlan(context, viewModel),
                onInvite: () => _invite(viewModel),
                onNewExpense: () => _openAddExpense(context, viewModel, group.id, group.nome),
                onSetPix: () => _setPix(viewModel),
              ),
              GroupExpensesTab(viewModel: viewModel),
              GroupPlanTab(viewModel: viewModel, active: _tabIndex == GroupDetailScreen.planTab),
              GroupPeopleTab(viewModel: viewModel),
            ],
          ),
        ),
      ),
      // Encerrada não aceita despesa nova (o backend recusa): sem a barra.
      bottomNavigationBar: group.finalizado
          ? null
          : _BottomActionBar(onNewExpense: () => _openAddExpense(context, viewModel, group.id, group.nome)),
    );
  }

  /// "Primeiros passos" > convidar: a mesma folha da aba Pessoas.
  Future<void> _invite(GroupDetailViewModel viewModel) async {
    final n = await showInviteToGroupSheet(
      context,
      alreadyIn: viewModel.memberAndInvitedIds,
      onInvite: viewModel.inviteMembers,
    );
    if (n == null || n == 0 || !mounted) return;
    AppSnackBar.show(
      context,
      n == 1 ? 'Convite enviado. A pessoa entra quando aceitar.' : '$n convites enviados. Cada um entra quando aceitar.',
      tone: SnackTone.success,
    );
  }

  /// "Primeiros passos" > Pix: o mesmo diálogo do Perfil, sem sair da panela.
  Future<void> _setPix(GroupDetailViewModel viewModel) async {
    final auth = context.read<AuthViewModel>();
    final user = auth.user;
    if (user == null) return;
    final profile = ProfileViewModel(authViewModel: auth);
    final ok = await showEditPixDialog(context, profile, currentNome: user.nome, currentChavePix: user.chavePix);
    profile.dispose();
    if (ok == true && mounted) {
      AppSnackBar.show(context, 'Chave Pix cadastrada.', tone: SnackTone.success);
      viewModel.refresh();
    }
  }

  Future<void> _editGroup(GroupDetailViewModel viewModel) async {
    final changed = await showEditGroupSheet(context, viewModel);
    if (changed == true && mounted) {
      AppSnackBar.show(context, 'Panela atualizada.', tone: SnackTone.success);
    }
  }

  Future<void> _openAddExpense(
    BuildContext context,
    GroupDetailViewModel viewModel,
    String groupId,
    String groupName,
  ) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        // Modal: sobe de baixo e fecha no "x" (mesma família da Nova panela).
        fullscreenDialog: true,
        builder: (_) => AddExpenseScreen(groupId: groupId, groupName: groupName),
      ),
    );
    if (saved == true) {
      viewModel.refresh();
      if (!mounted) return;
      // A confirmação é a animação da Nova despesa; aqui a panela já abre
      // em Despesas, com a nova no topo (o antigo aviso "Ver" não fazia nada
      // e não sumia, autor 31/10).
      setState(() => _tabIndex = 1);
    }
  }

  /// Com planejamento salvo, o lugar dele é a aba Plano. Sem nada planejado, o
  /// card já é "Planejar esta panela": entra direto no passo a passo. A
  /// `PlanScreen` (RF03) fecha com `pop(true)` se alguma escrita no planejamento
  /// teve sucesso — mesmo gancho da "Nova despesa" acima.
  Future<void> _openPlan(BuildContext context, GroupDetailViewModel viewModel) async {
    if (viewModel.plan?.hasContent ?? false) {
      setState(() => _tabIndex = GroupDetailScreen.planTab);
      return;
    }
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PlanScreen(groupId: viewModel.groupId, startWizard: true),
      ),
    );
    if (changed == true) {
      viewModel.refresh();
    } else {
      viewModel.refreshPlanDraft();
    }
  }
}

/// Barra de ação fixa: só "Nova despesa". O botão compartilhar (`share-2`)
/// do handoff saiu (M5 do piloto) — mostrava "ainda não está disponível".
class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({required this.onNewExpense});

  final VoidCallback onNewExpense;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: BottomBarSafeArea(
        minimum: 30,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 14, AppSpacing.lg, 0),
          child: GuideTarget(
            id: 'group.newExpense',
            child: AppButton(
              label: 'Nova despesa',
              icon: LucideIcons.plus,
              variant: AppButtonVariant.dark,
              height: 50,
              onPressed: onNewExpense,
            ),
          ),
        ),
      ),
    );
  }
}

/// Carregando a panela: a mesma silhueta da tela pronta (faixa `ink` com
/// título, herói e abas; cartões no corpo) em vez de um spinner solto, pra
/// a transição de entrada já mostrar "onde as coisas vão ficar". O voltar é
/// real desde o primeiro frame.
class GroupDetailSkeleton extends StatelessWidget {
  const GroupDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: colors.paper,
      body: InkHeaderLayout(
        header: Container(
          width: double.infinity,
          decoration: colors.inkHeader,
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, topInset + 12, AppSpacing.lg, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkIconButton(
                icon: LucideIcons.arrowLeft,
                tooltip: 'Voltar',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 18),
              const Skeleton(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mesmas alturas da faixa pronta (título 29, sub 17, herói 46,
                    // abas 44): a tela não "pula" quando o dado chega.
                    SkeletonBox(width: 210, height: 28, radius: 8, onInk: true),
                    SizedBox(height: 6),
                    SkeletonBox(width: 80, height: 13, onInk: true),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        SkeletonBox(width: 110, height: 44, radius: 8, onInk: true),
                        SizedBox(width: 28),
                        SkeletonBox(width: 110, height: 44, radius: 8, onInk: true),
                      ],
                    ),
                    SizedBox(height: 20),
                    SkeletonBox(width: double.infinity, height: 44, radius: 14, onInk: true),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: const SkeletonList(count: 3, card: SkeletonCard(footer: true)),
      ),
      // Reserva o lugar da barra "Nova despesa" (mesma altura), sem botão
      // ativo enquanto a panela não carregou.
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: const BottomBarSafeArea(
          minimum: 30,
          child: Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, 14, AppSpacing.lg, 0),
            child: Skeleton(
              child: SkeletonBox(width: double.infinity, height: 50, radius: AppRadius.button),
            ),
          ),
        ),
      ),
    );
  }
}
