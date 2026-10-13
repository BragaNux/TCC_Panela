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
    this.onMore,
  });

  final GroupDetailViewModel viewModel;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onBack;
  /// Menu ⋯ da panela — `null` esconde o botão (pós-piloto M5: os três
  /// itens que ele tinha levavam a telas ainda não implementadas).
  final VoidCallback? onMore;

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
              _HeaderIconButton(icon: LucideIcons.arrowLeft, tooltip: 'Voltar', onPressed: onBack, colors: colors),
              const Spacer(),
              StatusBadge(
                label: group.finalizado ? 'Encerrada' : 'Aberta',
                tone: group.finalizado ? StatusBadgeTone.neutral : StatusBadgeTone.receber,
                dot: !group.finalizado,
                onDark: true,
              ),
              const Spacer(),
              if (onMore != null)
                _HeaderIconButton(icon: LucideIcons.moreHorizontal, tooltip: 'Mais opções', onPressed: onMore!, colors: colors)
              else
                const SizedBox(width: AppSpacing.minTouchTarget),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            group.nome,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.screenTitleLarge.on(colors.textOnInk),
          ),
          const SizedBox(height: 4),
          // Contador de pessoas (A3 do piloto): os convites pendentes
          // aparecem aqui também, pra quem acabou de criar a panela não achar
          // que os convidados se perderam.
          Text(viewModel.peopleCountLabel, style: AppTypography.listRowSub.on(colors.mutedOnInk)),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Os dois números dividem o espaço que sobra da pilha de
              // avatares e encolhem (`FittedBox` no `_HeroStat`) se não
              // couberem, em vez de estourar a linha num celular estreito.
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: _HeroStat(label: 'TOTAL NA PANELA', value: viewModel.totalNaPanela, colors: colors),
                    ),
                    const SizedBox(width: 14),
                    Container(width: 1, height: 34, color: const Color(0xFF33362C)),
                    const SizedBox(width: 14),
                    // Neutro de propósito (M4 do piloto): "sua parte" é quanto
                    // da despesa total cabe a você, não dinheiro a receber — em
                    // verde era lido como "tenho R$ X a receber".
                    Flexible(
                      child: _HeroStat(label: 'SUA PARTE', value: viewModel.suaParte, colors: colors),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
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
  const _HeaderIconButton({required this.icon, required this.tooltip, required this.onPressed, required this.colors});

  final IconData icon;

  /// Rótulo do botão só-ícone — também é o que o leitor de tela anuncia.
  final String tooltip;
  final VoidCallback onPressed;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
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
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value, required this.colors});

  final String label;
  final double value;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.fade,
          style: AppTypography.heroLabel.on(colors.mutedOnInk),
        ),
        const SizedBox(height: 3),
        // `scaleDown`: valor grande (R$ 12.345,67) em celular estreito
        // encolhe em vez de estourar a linha do herói.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: MoneyText(
            value,
            size: 24,
            tone: MoneyTone.neutral,
            style: TextStyle(color: colors.textOnInk, fontWeight: FontWeight.w700),
          ),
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
  // Era 9 (o `marginLeft: -9` do handoff): no Android o "+N" cobria a
  // última letra das iniciais do avatar anterior ("AS" virava "A"). 6 ainda
  // sobrepõe, mas deixa as iniciais inteiras.
  static const _overlap = 6.0;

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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Claro (handoff 1b): ativa `surface` com rótulo `text`; inativa
    // transparente com `textOnInk` a 72%.
    // Escuro: `surface` (#22241d) sobre o `ink` (#0f100c) quase sumia nas
    // prints finais. A ativa vira uma "lingueta" da área de conteúdo — mesma
    // cor do fundo dela (`paper`, o `Scaffold` da tela), contorno
    // `lineStrong` em cima e dos lados (sem a base, pra emendar no conteúdo)
    // e rótulo `text` (~15:1); a inativa usa `mutedOnInk`.
    final activeBg = isDark ? colors.paper : colors.surface;
    final inactiveFg = isDark ? colors.mutedOnInk : colors.textOnInk.withValues(alpha: 0.72);
    final edge = BorderSide(color: colors.lineStrong);

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: radius,
            border: selected && isDark ? Border(top: edge, left: edge, right: edge) : null,
          ),
          child: Material(
            type: MaterialType.transparency,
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
                      color: selected ? colors.text : inactiveFg,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
