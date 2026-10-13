import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../expenses/presentation/screens/add_expense_screen.dart';
import '../../../planning/presentation/screens/plan_screen.dart';
import '../viewmodels/group_detail_viewmodel.dart';
import '../widgets/group_expenses_tab.dart';
import '../widgets/group_header.dart';
import '../widgets/group_people_tab.dart';
import '../widgets/group_summary_tab.dart';

/// "Panela aberta" (1b) — de 6 abas (app RN antigo) para 3: Resumo,
/// Despesas, Pessoas. Config/Resumo-PDF/Convidar saíram da barra e viraram
/// menu (⋯) no header, seguindo o handoff — e depois do piloto de
/// usabilidade o menu foi escondido até esses destinos existirem (M5).
class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthViewModel>().user!.id;

    return ChangeNotifierProvider(
      create: (_) => GroupDetailViewModel(groupId: groupId, currentUserId: currentUserId),
      child: const _GroupDetailBody(),
    );
  }
}

class _GroupDetailBody extends StatefulWidget {
  const _GroupDetailBody();

  @override
  State<_GroupDetailBody> createState() => _GroupDetailBodyState();
}

class _GroupDetailBodyState extends State<_GroupDetailBody> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GroupDetailViewModel>();
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      return Scaffold(
        backgroundColor: colors.paper,
        body: Center(child: CircularProgressIndicator(color: colors.receber)),
      );
    }

    if (viewModel.status == LoadStatus.error || viewModel.group == null) {
      return Scaffold(
        backgroundColor: colors.paper,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.cookingPot, size: 28, color: colors.textMuted),
                  const SizedBox(height: 10),
                  Text(
                    viewModel.errorMessage ?? 'Não foi possível carregar a panela.',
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
          ),
        ),
      );
    }

    final group = viewModel.group!;

    return Scaffold(
      backgroundColor: colors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Sem `onMore`: o menu ⋯ tinha só "Configurações da panela",
            // "Resumo em PDF" e "Convidar para a panela", os três levando a
            // telas ainda não implementadas (M5 do piloto) — o botão some até
            // existir um destino real. O PDF (`GET /api/reports/group/{id}/
            // pdf`) precisaria de pacote novo pra salvar/abrir arquivo no
            // Android (`share_plus`/`open_filex`), fora deste lote.
            GroupHeader(
              viewModel: viewModel,
              tabIndex: _tabIndex,
              onTabChanged: (i) => setState(() => _tabIndex = i),
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: IndexedStack(
                index: _tabIndex,
                children: [
                  GroupSummaryTab(
                    viewModel: viewModel,
                    onOpenPlan: () => _openPlan(context, viewModel),
                    // A2 do piloto: o card "Planejar com IA" só abre a tela;
                    // a sugestão roda quando a pessoa toca "Sugerir itens
                    // com IA" lá dentro (antes disparava sozinha).
                    onPlanWithAi: () => _openPlan(context, viewModel),
                  ),
                  GroupExpensesTab(viewModel: viewModel),
                  GroupPeopleTab(viewModel: viewModel),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomActionBar(
        onNewExpense: () => _openAddExpense(context, viewModel, group.id, group.nome),
      ),
    );
  }

  Future<void> _openAddExpense(
    BuildContext context,
    GroupDetailViewModel viewModel,
    String groupId,
    String groupName,
  ) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddExpenseScreen(groupId: groupId, groupName: groupName)),
    );
    if (saved == true) {
      viewModel.refresh();
    }
  }

  /// `PlanScreen` (RF03) fecha com `pop(true)` se alguma escrita no
  /// planejamento teve sucesso — mesmo gancho da "Nova despesa" acima.
  Future<void> _openPlan(BuildContext context, GroupDetailViewModel viewModel) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PlanScreen(groupId: viewModel.groupId)),
    );
    if (changed == true) {
      viewModel.refresh();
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
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 30),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 14, AppSpacing.lg, 0),
          child: AppButton(
            label: 'Nova despesa',
            icon: LucideIcons.plus,
            variant: AppButtonVariant.dark,
            height: 50,
            onPressed: onNewExpense,
          ),
        ),
      ),
    );
  }
}
