import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/group_models.dart';
import '../viewmodels/groups_list_viewmodel.dart';
import 'group_detail_screen.dart';

/// Aba "Panelas" — lista de grupos do usuário.
///
/// **Não é uma das 9 telas desenhadas** no handoff de redesign (sem frame
/// em `Panela Redesenho.dc.html`); é só o suficiente pra validar
/// `GroupDetailScreen` (1b) de ponta a ponta contra o backend real — cards
/// básicos com nome + total, usando os tokens de design já existentes. Ver
/// `PROGRESS.md`.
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
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Panelas',
              subtitle: 'Suas panelas abertas e finalizadas',
            ),
            Expanded(child: _buildBody(context, viewModel)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, GroupsListViewModel viewModel) {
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
              Icon(LucideIcons.cookingPot, size: 28, color: colors.textMuted),
              const SizedBox(height: 10),
              Text(
                viewModel.errorMessage ?? 'Não foi possível carregar suas panelas.',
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

    if (viewModel.groups.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.cookingPot, size: 28, color: colors.textMuted),
              const SizedBox(height: 10),
              Text(
                'Você ainda não faz parte de nenhuma panela.',
                textAlign: TextAlign.center,
                style: AppTypography.body.on(colors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: colors.receber,
      onRefresh: viewModel.refresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: viewModel.groups.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final group = viewModel.groups[index];
          final total = viewModel.totals[group.id] ?? 0;
          return _GroupCard(group: group, total: total);
        },
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group, required this.total});

  final Group group;
  final double total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: group.id)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listRowName.copyWith(fontSize: 14.5).on(colors.text),
                ),
                const SizedBox(height: 6),
                StatusBadge(
                  label: group.finalizado ? 'Encerrada' : 'Aberta',
                  // HE14: na lista o chip é só estado (neutro); o verde fica no
                  // chip do header da panela, que o handoff define.
                  tone: StatusBadgeTone.neutral,
                  dot: !group.finalizado,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          MoneyText(total, size: 16, tone: MoneyTone.neutral),
        ],
      ),
    );
  }
}
