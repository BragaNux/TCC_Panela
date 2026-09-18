import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/group_models.dart';
import '../viewmodels/group_detail_viewmodel.dart';

/// Verde fixo (o mesmo do tema escuro, `#4ec294`) pro valor "SUA PARTE"
/// continuar legível sobre a faixa `ink`, que é sempre escura nos dois
/// temas do app — mesma ideia do `StatusBadge.onDark`, só que `MoneyText`
/// ainda não tem essa variante (é o único lugar do handoff que renderiza
/// dinheiro com tom semântico direto sobre o header).
const _kSuaParteOnInk = Color(0xFF4EC294);

/// Faixa `ink` de `GroupDetailScreen` (1b): voltar/status/menu, nome da
/// panela, total/sua parte + pilha de avatares, e as 3 abas (Resumo,
/// Despesas, Pessoas) — as abas ficam dentro da própria faixa escura (por
/// isso a cor do texto inativo é `rgba(244,241,234,.72)`, legível só sobre
/// fundo escuro).
class GroupHeader extends StatelessWidget {
  const GroupHeader({
    super.key,
    required this.viewModel,
    required this.tabIndex,
    required this.onTabChanged,
    required this.onBack,
    required this.onMore,
  });

  final GroupDetailViewModel viewModel;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onBack;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.of(context).padding.top;
    final group = viewModel.group!;
    final members = viewModel.membersByPaidDesc;

    const maxAvatars = 2;
    final visibleMembers = members.take(maxAvatars).toList();
    final remaining = members.length - visibleMembers.length;

    return Container(
      width: double.infinity,
      color: colors.ink,
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, topInset + 12, AppSpacing.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _HeaderIconButton(icon: LucideIcons.arrowLeft, onPressed: onBack, colors: colors),
              const Spacer(),
              StatusBadge(
                label: group.finalizado ? 'Encerrada' : 'Aberta',
                tone: group.finalizado ? StatusBadgeTone.neutral : StatusBadgeTone.receber,
                dot: !group.finalizado,
                onDark: true,
              ),
              const Spacer(),
              _HeaderIconButton(icon: LucideIcons.moreHorizontal, onPressed: onMore, colors: colors),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            group.nome,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.screenTitleLarge.on(colors.textOnInk),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _HeroStat(label: 'TOTAL NA PANELA', value: viewModel.totalNaPanela, colors: colors),
              const SizedBox(width: 14),
              Container(width: 1, height: 34, color: const Color(0xFF33362C)),
              const SizedBox(width: 14),
              _HeroStat(
                label: 'SUA PARTE',
                value: viewModel.suaParte,
                colors: colors,
                valueColor: _kSuaParteOnInk,
              ),
              const Spacer(),
              _AvatarStack(visibleMembers: visibleMembers, remaining: remaining, colors: colors),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _TabButton(label: 'Resumo', selected: tabIndex == 0, onTap: () => onTabChanged(0), colors: colors),
              const SizedBox(width: 6),
              _TabButton(label: 'Despesas', selected: tabIndex == 1, onTap: () => onTabChanged(1), colors: colors),
              const SizedBox(width: 6),
              _TabButton(label: 'Pessoas', selected: tabIndex == 2, onTap: () => onTabChanged(2), colors: colors),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({required this.icon, required this.onPressed, required this.colors});

  final IconData icon;
  final VoidCallback onPressed;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.minTouchTarget,
      height: AppSpacing.minTouchTarget,
      child: Material(
        color: colors.inkAlt,
        borderRadius: BorderRadius.circular(AppRadius.chip + 2),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.chip + 2),
          onTap: onPressed,
          child: Icon(icon, size: 19, color: const Color(0xFFD9D6CB)),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value, required this.colors, this.valueColor});

  final String label;
  final double value;
  final AppColors colors;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTypography.heroLabel.on(colors.mutedOnInk)),
        const SizedBox(height: 3),
        MoneyText(
          value,
          size: 24,
          tone: MoneyTone.neutral,
          style: TextStyle(color: valueColor ?? colors.textOnInk, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.visibleMembers, required this.remaining, required this.colors});

  final List<GroupMember> visibleMembers;
  final int remaining;
  final AppColors colors;

  static const _size = 30.0;
  static const _overlap = 9.0;

  @override
  Widget build(BuildContext context) {
    final totalCount = visibleMembers.length + (remaining > 0 ? 1 : 0);
    if (totalCount == 0) return const SizedBox.shrink();

    final width = _size + (totalCount - 1) * (_size - _overlap);
    final children = <Widget>[];

    for (var i = 0; i < visibleMembers.length; i++) {
      children.add(Positioned(
        left: i * (_size - _overlap),
        child: MemberAvatar(
          name: visibleMembers[i].nome,
          size: _size,
          radius: _size / 2,
          backgroundColor: colors.share[i % colors.share.length],
          foregroundColor: Colors.white,
          fontSize: 11,
          borderColor: colors.ink,
        ),
      ));
    }

    if (remaining > 0) {
      children.add(Positioned(
        left: visibleMembers.length * (_size - _overlap),
        child: Container(
          width: _size,
          height: _size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.inkAlt,
            borderRadius: BorderRadius.circular(_size / 2),
            border: Border.all(color: colors.ink, width: 2),
          ),
          child: Text(
            '+$remaining',
            style: GoogleFonts.archivo(fontSize: 10.5, fontWeight: FontWeight.w600, color: colors.mutedOnInk),
          ),
        ),
      ));
    }

    return SizedBox(width: width, height: _size, child: Stack(children: children));
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.selected, required this.onTap, required this.colors});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14));

    return Expanded(
      child: Material(
        color: selected ? colors.surface : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                label,
                style: AppTypography.meta.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? colors.text : colors.textOnInk.withValues(alpha: 0.72),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
