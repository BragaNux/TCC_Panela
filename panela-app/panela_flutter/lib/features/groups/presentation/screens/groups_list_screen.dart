import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../dashboard/data/dashboard_models.dart';
import '../../../dashboard/presentation/widgets/open_group_card.dart';
import '../../data/group_models.dart';
import '../viewmodels/groups_list_viewmodel.dart';
import 'group_detail_screen.dart';

/// Aba "Panelas": todas as panelas do usuário, abertas primeiro.
///
/// Não tem frame próprio no handoff; usa o mesmo cartão de "Panelas abertas"
/// do Início (pessoas, despesas, total, "você deve"/"sobra pra você" e a
/// barra de quem pagou o quê), com o selo "Encerrada" nas finalizadas. Antes
/// era só nome + total, e a pessoa precisava abrir cada panela pra saber
/// como estava nela.
///
/// Espera um `GroupsListViewModel` provido acima (é `RootShell` quem cria e
/// mantém — assim a rota modal "Nova panela" consegue pedir `refresh()`
/// quando cria uma panela, já que o `IndexedStack` mantém esta aba viva e
/// ela não recarrega sozinha ao voltar).
class GroupsListScreen extends StatelessWidget {
  const GroupsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GroupsListViewModel>();
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.paper,
      body: InkHeaderLayout(
        header: ScreenHeader(title: 'Panelas', subtitle: _subtitle(viewModel)),
        body: _buildBody(context, viewModel),
      ),
    );
  }

  /// "2 abertas · 1 encerrada" (o subtítulo fixo dizia sempre a mesma coisa).
  String _subtitle(GroupsListViewModel viewModel) {
    if (viewModel.status != LoadStatus.loaded) return 'Suas panelas abertas e encerradas';
    final open = viewModel.openGroups.length;
    final closed = viewModel.closedGroups.length;
    if (open + closed == 0) return 'Nenhuma panela ainda';
    final parts = [
      if (open > 0) open == 1 ? '1 aberta' : '$open abertas',
      if (closed > 0) closed == 1 ? '1 encerrada' : '$closed encerradas',
    ];
    return parts.join(' · ');
  }

  Widget _buildBody(BuildContext context, GroupsListViewModel viewModel) {
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      return const SkeletonList(card: SkeletonCard(leading: false, footer: true));
    }

    if (viewModel.status == LoadStatus.error) {
      return Center(
        child: EmptyState(
          icon: LucideIcons.cookingPot,
          error: true,
          message: viewModel.errorMessage ?? 'Não foi possível carregar suas panelas.',
          actionLabel: 'Tentar de novo',
          actionIcon: LucideIcons.rotateCw,
          onAction: viewModel.refresh,
        ),
      );
    }

    if (viewModel.groups.isEmpty) {
      // A ação é o "+" da barra de abas (único caminho pra criar), então o
      // estado vazio só aponta pra ele.
      return const Center(
        child: EmptyState(
          icon: LucideIcons.cookingPot,
          title: 'Nenhuma panela ainda',
          message: 'Você ainda não faz parte de nenhuma panela. Toque no "+" para abrir a primeira.',
        ),
      );
    }

    final open = viewModel.openGroups;
    final closed = viewModel.closedGroups;
    var index = 0;
    final children = <Widget>[];

    void section(String label, List<Group> groups) {
      if (groups.isEmpty) return;
      if (children.isNotEmpty) children.add(const SizedBox(height: 22));
      children.add(Entrance(index: index++, child: _SectionLabel('$label · ${groups.length}')));
      for (final group in groups) {
        children
          ..add(const SizedBox(height: 10))
          ..add(
            Entrance(
              index: index++,
              child: OpenGroupCard(
                summary: viewModel.summaries[group.id] ?? _emptySummary(group),
                onTap: () => _openGroup(context, viewModel, group),
              ),
            ),
          );
      }
    }

    section('ABERTAS', open);
    section('ENCERRADAS', closed);

    return EntranceGroup(
      child: RefreshIndicator(
        color: colors.receber,
        onRefresh: viewModel.refresh,
        child: ListView(
          // Sempre rolável: o "puxar pra atualizar" funciona com 1 cartão só.
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 22, AppSpacing.lg, AppSpacing.xl),
          children: children,
        ),
      ),
    );
  }

  Future<void> _openGroup(BuildContext context, GroupsListViewModel viewModel, Group group) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: group.id)));
    // Despesa nova, acerto ou panela encerrada lá dentro mudam o cartão.
    viewModel.refresh();
  }

  static OpenGroupSummary _emptySummary(Group group) => OpenGroupSummary(
        group: group,
        activeMemberCount: 0,
        expenseCount: 0,
        total: 0,
        saldoUsuario: 0,
        paidShares: const [],
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: AppTypography.label.on(context.colors.textMuted)),
    );
  }
}
