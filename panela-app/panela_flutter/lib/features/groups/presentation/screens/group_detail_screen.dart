import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/placeholder_screen.dart';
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
/// menu (⋯) no header, seguindo o handoff.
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
            GroupHeader(
              viewModel: viewModel,
              tabIndex: _tabIndex,
              onTabChanged: (i) => setState(() => _tabIndex = i),
              onBack: () => Navigator.of(context).maybePop(),
              onMore: () => _showMoreMenu(context),
            ),
            Expanded(
              child: IndexedStack(
                index: _tabIndex,
                children: [
                  GroupSummaryTab(
                    viewModel: viewModel,
                    onOpenPlan: () => _openPlan(context, viewModel, autoSuggest: false),
                    onPlanWithAi: () => _openPlan(context, viewModel, autoSuggest: true),
                  ),
                  GroupExpensesTab(viewModel: viewModel),
                  GroupPeopleTab(
                    viewModel: viewModel,
                    onInvite: () => _openPlaceholder(context, 'Convidar para a panela', LucideIcons.userPlus),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomActionBar(
        onNewExpense: () => _openAddExpense(context, viewModel, group.id, group.nome),
        onShare: () => _showComingSoon(context, 'Compartilhar panela'),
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
  Future<void> _openPlan(
    BuildContext context,
    GroupDetailViewModel viewModel, {
    required bool autoSuggest,
  }) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PlanScreen(groupId: viewModel.groupId, autoSuggest: autoSuggest)),
    );
    if (changed == true) {
      viewModel.refresh();
    }
  }

  void _openPlaceholder(BuildContext context, String title, IconData icon) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (innerContext) => PlaceholderScreen(
          title: title,
          icon: icon,
          onBack: () => Navigator.of(innerContext).maybePop(),
          backIcon: LucideIcons.x,
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label ainda não está disponível.')),
    );
  }

  void _showMoreMenu(BuildContext context) {
    final colors = context.colors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              _MoreMenuItem(
                icon: LucideIcons.pencil,
                label: 'Configurações da panela',
                onTap: () => _selectMoreMenu(sheetContext, 'Configurações da panela', LucideIcons.pencil),
              ),
              _MoreMenuItem(
                icon: LucideIcons.download,
                label: 'Resumo em PDF',
                onTap: () => _selectMoreMenu(sheetContext, 'Resumo em PDF', LucideIcons.download),
              ),
              _MoreMenuItem(
                icon: LucideIcons.userPlus,
                label: 'Convidar para a panela',
                onTap: () => _selectMoreMenu(sheetContext, 'Convidar para a panela', LucideIcons.userPlus),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _selectMoreMenu(BuildContext sheetContext, String title, IconData icon) {
    Navigator.of(sheetContext).pop();
    _openPlaceholder(sheetContext, title, icon);
  }
}

class _MoreMenuItem extends StatelessWidget {
  const _MoreMenuItem({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      leading: Icon(icon, size: 19, color: colors.textBody),
      title: Text(label, style: AppTypography.listRowName.copyWith(fontSize: 14).on(colors.text)),
      onTap: onTap,
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({required this.onNewExpense, required this.onShare});

  final VoidCallback onNewExpense;
  final VoidCallback onShare;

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
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Nova despesa',
                  icon: LucideIcons.plus,
                  variant: AppButtonVariant.dark,
                  height: 50,
                  onPressed: onNewExpense,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 50,
                height: 50,
                child: Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    onTap: onShare,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        border: Border.all(color: colors.lineStrong),
                      ),
                      child: Icon(LucideIcons.share2, size: 18, color: colors.textBody),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
