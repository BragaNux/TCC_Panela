import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_haptics.dart';
import '../../../../core/widgets/ink_icon_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/group_avatar.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../onboarding/guide/guide.dart';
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
    this.onEdit,
  });

  final GroupDetailViewModel viewModel;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onBack;

  /// Menu ⋯ da panela — `null` esconde o botão (pós-piloto M5: os três
  /// itens que ele tinha levavam a telas ainda não implementadas).
  final VoidCallback? onMore;

  /// "Editar panela" (foto, nome, descrição). Também abre ao tocar a foto.
  final VoidCallback? onEdit;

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
              InkIconButton(icon: LucideIcons.arrowLeft, tooltip: 'Voltar', onPressed: onBack),
              const Spacer(),
              // Sem o menu ⋯, o status fica no canto direito (centralizado
              // entre o voltar e um vazio ele parecia um título solto).
              StatusBadge(
                label: group.finalizado ? 'Encerrada' : 'Aberta',
                // Encerrada em vermelho, aberta em verde (autor, 31/10).
                tone: group.finalizado ? StatusBadgeTone.pagar : StatusBadgeTone.receber,
                dot: true,
                onDark: true,
              ),
              if (onEdit != null) ...[
                const SizedBox(width: 10),
                InkIconButton(icon: LucideIcons.pencil, tooltip: 'Editar panela', iconSize: 17, onPressed: onEdit),
              ],
              if (onMore != null) ...[
                const SizedBox(width: 10),
                InkIconButton(icon: LucideIcons.moreHorizontal, tooltip: 'Mais opções', onPressed: onMore),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              // Foto da panela (autor, 31/10); sem foto, o ícone da panela.
              GestureDetector(
                onTap: onEdit,
                child: GroupAvatar(
                  fotoUrl: group.fotoUrl,
                  size: 54,
                  radius: 17,
                  backgroundColor: colors.inkAlt,
                  iconColor: kIconOnInk,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      group.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.screenTitleLarge.on(colors.textOnInk),
                    ),
                    const SizedBox(height: 4),
                    // Contador de pessoas (A3 do piloto): os convites
                    // pendentes aparecem aqui também, pra quem acabou de criar
                    // a panela não achar que os convidados se perderam.
                    Text(viewModel.peopleCountLabel, style: AppTypography.listRowSub.on(colors.mutedOnInk)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GuideTarget(
            id: 'group.hero',
            child: Row(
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
                      // Saldo final, não "sua parte" (teste de usabilidade,
                      // 02/11: "SUA PARTE R$ 150" foi lido como dívida). Neutro
                      // de propósito: header nunca leva verde (M4 do piloto); a
                      // cor e o "pra quem" ficam no cartão "Seu acerto" do Resumo.
                      Flexible(
                        child: _HeroStat(
                          label: viewModel.positionLabel,
                          value: viewModel.positionValue,
                          colors: colors,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _AvatarStack(visibleMembers: visibleMembers, remaining: remaining, colors: colors),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GuideTarget(
            id: 'group.tabs',
            child: _TabsBar(
              labels: const ['Resumo', 'Despesas', 'Plano', 'Pessoas'],
              index: tabIndex,
              onTap: onTabChanged,
              colors: colors,
            ),
          ),
        ],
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
          child: AnimatedMoneyText(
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
      children.add(
        Positioned(
          left: i * (_size - _overlap),
          child: MemberAvatar(
            userId: visibleMembers[i].userId,
            name: visibleMembers[i].nome,
            size: _size,
            radius: _size / 2,
            backgroundColor: colors.share[i % colors.share.length],
            foregroundColor: Colors.white,
            fontSize: 11,
            borderColor: colors.ink,
          ),
        ),
      );
    }

    if (remaining > 0) {
      children.add(
        Positioned(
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
        ),
      );
    }

    return SizedBox(
      width: width,
      height: _size,
      child: Stack(children: children),
    );
  }
}

/// As abas da panela. A aba ativa é uma "lingueta" (handoff: fundo
/// `surface` no claro; no escuro, `paper` com contorno `lineStrong` sem a
/// base, emendando no conteúdo) que **desliza** até a aba tocada
/// ([AppMotion.medium], [AppMotion.emphasized]) enquanto o rótulo troca de
/// cor. Antes cada aba fazia fade do próprio fundo e, no meio da troca, as
/// duas ficavam cinza sobre o `ink`.
class _TabsBar extends StatelessWidget {
  const _TabsBar({required this.labels, required this.index, required this.onTap, required this.colors});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;
  final AppColors colors;

  static const _gap = 6.0;
  static const _height = 44.0;
  static const _radius = BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? colors.paper : colors.surface;
    final inactiveFg = isDark ? colors.mutedOnInk : colors.textOnInk.withValues(alpha: 0.72);
    final edge = BorderSide(color: colors.lineStrong);
    final duration = AppMotion.durationOf(context, AppMotion.medium);

    return SizedBox(
      height: _height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = (constraints.maxWidth - _gap * (labels.length - 1)) / labels.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: AppMotion.emphasized,
                left: index * (tabWidth + _gap),
                top: 0,
                bottom: 0,
                width: tabWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: activeBg,
                    borderRadius: _radius,
                    border: isDark ? Border(top: edge, left: edge, right: edge) : null,
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++) ...[
                    if (i > 0) const SizedBox(width: _gap),
                    Expanded(
                      child: Semantics(
                        selected: i == index,
                        button: true,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            borderRadius: _radius,
                            onTap: () {
                              if (i != index) AppHaptics.selection();
                              onTap(i);
                            },
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: duration,
                                curve: AppMotion.emphasized,
                                style: AppTypography.meta.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: i == index ? colors.text : inactiveFg,
                                ),
                                // Quatro abas em celular estreito ou com fonte
                                // grande: o rótulo encolhe em vez de quebrar.
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(labels[i], maxLines: 1, softWrap: false),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
