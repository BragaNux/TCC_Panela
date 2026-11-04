import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../planning/data/plan_models.dart';
import '../../../planning/presentation/widgets/plan_format.dart';
import '../../../onboarding/data/onboarding_store.dart';
import '../../../people/presentation/person_sheet.dart';
import '../../../planning/presentation/widgets/plan_progress_bar.dart';
import '../../data/group_models.dart';
import '../viewmodels/group_detail_viewmodel.dart';
import 'group_ai_summary_card.dart';
import 'group_closing.dart';

/// Aba "Resumo" de `GroupDetailScreen` (1b): orçamento (RF03), quem pagou o
/// quê, acerto sugerido e os dois blocos de IA — "Entender as contas com IA"
/// (resumo, RF07) e "Planejar com IA" (abre a `PlanScreen`, RF03). Fechamento:
/// encerrada, o cartão "Panela encerrada" abre a aba (com o relatório final);
/// aberta, "Fechar a panela" fica no fim (relatório parcial e encerrar).
class GroupSummaryTab extends StatelessWidget {
  const GroupSummaryTab({
    super.key,
    required this.viewModel,
    required this.onOpenPlan,
    this.onInvite,
    this.onNewExpense,
    this.onSetPix,
  });

  final GroupDetailViewModel viewModel;

  /// Ações dos "Primeiros passos". Sem elas (testes antigos), o cartão some.
  final VoidCallback? onInvite;
  final VoidCallback? onNewExpense;
  final VoidCallback? onSetPix;

  /// Abre a `PlanScreen` (card "Orçamento" / CTA "Planejar esta panela").
  final VoidCallback onOpenPlan;


  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final members = viewModel.membersByPaidDesc;
    final paid = viewModel.paidByMember;
    final total = viewModel.totalNaPanela;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: staggered(gap: 12, [
        if (viewModel.isFinalized) GroupClosedCard(viewModel: viewModel),
        if (!viewModel.isFinalized && onInvite != null && onNewExpense != null && onSetPix != null)
          _FirstStepsCard(
            viewModel: viewModel,
            onInvite: onInvite!,
            onOpenPlan: onOpenPlan,
            onNewExpense: onNewExpense!,
            onSetPix: onSetPix!,
          ),
        if (viewModel.expenses.isNotEmpty) _MySettlementCard(viewModel: viewModel),
        _BudgetCard(plan: viewModel.plan, hasDraft: viewModel.hasPlanDraft, onTap: onOpenPlan),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quem pagou o quê',
                style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text),
              ),
              const SizedBox(height: 14),
              if (members.isEmpty)
                Text(
                  'Ninguém pagou nada ainda nesta panela.',
                  style: AppTypography.body.copyWith(fontSize: 12.5, color: colors.textMuted),
                )
              else
                for (var i = 0; i < members.length; i++) ...[
                  _PaidByRow(
                    userId: members[i].userId,
                    avatarName: members[i].nome,
                    label: viewModel.nameFor(members[i].userId),
                    amount: paid[members[i].userId] ?? 0,
                    total: total,
                    color: colors.share[i % colors.share.length],
                  ),
                  if (i != members.length - 1) const SizedBox(height: 11),
                ],
            ],
          ),
        ),
        AppCard(child: _SuggestedSettlementSection(viewModel: viewModel)),
        GroupAiSummaryCard(viewModel: viewModel),
        if (!viewModel.isFinalized) GroupCloseSection(viewModel: viewModel),
      ]),
    );
  }
}

/// Card "Orçamento" (RF03) no topo do Resumo: com plano/envelopes mostra
/// "realizado de planejado" + barra + resumo dos envelopes; sem nada
/// planejado vira o CTA tracejado "Planejar esta panela". Os dois abrem a
/// `PlanScreen`.
class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.plan, required this.hasDraft, required this.onTap});

  final PlanSnapshot? plan;

  /// Planejamento começado e não salvo neste aparelho.
  final bool hasDraft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final p = plan;

    if (p == null || !p.hasContent) {
      return DashedBorder(
        color: colors.surface,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(11)),
                    child: Icon(hasDraft ? LucideIcons.fileClock : LucideIcons.clipboardList, size: 17, color: colors.textBody),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasDraft ? 'Planejamento não salvo' : 'Planejar esta panela',
                          style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasDraft
                              ? 'Você começou e ainda não salvou. Toque pra continuar e salvar na última etapa.'
                              : 'Em 3 etapas: o evento, as reservas do orçamento (a IA ajuda) e a revisão.',
                          style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Icon(LucideIcons.chevronRight, size: 17, color: colors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final over = p.estourou;
    final count = p.itens.length;
    final worst = p.categoriaMaisEstourada;
    final String detail;
    if (hasDraft) {
      detail = 'Alterações não salvas. Toque pra continuar';
    } else if (count == 0) {
      detail = 'Sem reservas ainda. Toque pra adicionar';
    } else {
      final envelopes = count == 1 ? '1 reserva' : '$count reservas';
      if (worst != null) {
        detail = '$envelopes · estourou em ${planCategoryFor(worst).label.toLowerCase()}';
      } else if (over) {
        // Nenhuma categoria passou do previsto, mas o total da panela passou
        // do teto — o excesso veio de despesas sem envelope.
        detail = '$envelopes · passou do teto';
      } else {
        detail = '$envelopes · dentro do previsto';
      }
    }

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Orçamento',
                style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text),
              ),
              const Spacer(),
              if (over) const StatusBadge(label: 'Estourou', tone: StatusBadgeTone.pagar),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // Gasto não é "a receber": neutro, e `pagar` só quando estourou
              // (mesma correção M4 do "REALIZADO" da PlanScreen).
              AnimatedMoneyText(p.realizadoTotal, size: 20, tone: over ? MoneyTone.pagar : MoneyTone.neutral),
              Text(' de ', style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted)),
              MoneyText(p.planejadoTotal, size: 14, tone: MoneyTone.neutral),
            ],
          ),
          const SizedBox(height: 10),
          PlanProgressBar(fraction: p.fraction, over: over, height: 6),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(fontSize: 12, height: 1.2, color: colors.textMuted),
                ),
              ),
              const SizedBox(width: 8),
              Icon(LucideIcons.chevronRight, size: 16, color: colors.textMuted),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaidByRow extends StatelessWidget {
  const _PaidByRow({
    required this.userId,
    required this.avatarName,
    required this.label,
    required this.amount,
    required this.total,
    required this.color,
  });

  final String userId;
  final String avatarName;
  final String label;
  final double amount;
  final double total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fraction = total > 0 ? (amount / total).clamp(0.02, 1.0) : 0.02;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        MemberAvatar(
          userId: userId,
          name: avatarName,
          size: 32,
          radius: 10,
          backgroundColor: color,
          foregroundColor: Colors.white,
          fontSize: 12,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.text),
              ),
              const SizedBox(height: 5),
              SizedBox(
                width: double.infinity,
                child: GrowIn(
                  value: fraction,
                  builder: (context, v) => Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: v.clamp(0.0, 1.0),
                      child: Container(
                        height: 5,
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        MoneyText(amount, size: 14.5, tone: MoneyTone.neutral),
      ],
    );
  }
}

/// "Primeiros passos" (teste de usabilidade, 03/11): o app guia a ordem
/// certa numa panela nova. Os erros do teste foram de ordem e de etapa
/// esquecida: reserva criada sem orçamento (P2), planejamento preenchido e não
/// salvo (P10), chave Pix não salva (P2), e o P6 pediu um passo a passo. Cada
/// etapa se marca sozinha pelo que já existe na panela; a próxima pendente
/// ganha o botão que leva direto à ação. Some quando tudo está feito ou
/// quando a pessoa oculta.
class _FirstStepsCard extends StatefulWidget {
  const _FirstStepsCard({
    required this.viewModel,
    required this.onInvite,
    required this.onOpenPlan,
    required this.onNewExpense,
    required this.onSetPix,
  });

  final GroupDetailViewModel viewModel;
  final VoidCallback onInvite;
  final VoidCallback onOpenPlan;
  final VoidCallback onNewExpense;
  final VoidCallback onSetPix;

  @override
  State<_FirstStepsCard> createState() => _FirstStepsCardState();
}

class _Step {
  const _Step(this.title, this.hint, this.action, this.icon, this.done, this.onTap);

  final String title;
  final String hint;
  final String action;
  final IconData icon;
  final bool done;
  final VoidCallback onTap;
}

class _FirstStepsCardState extends State<_FirstStepsCard> {
  static const _store = OnboardingStore();
  bool _hidden = true; // até ler o aparelho, não pisca o cartão

  @override
  void initState() {
    super.initState();
    _store.firstStepsHidden(widget.viewModel.currentUserId, widget.viewModel.groupId).then((h) {
      if (mounted) setState(() => _hidden = h);
    });
  }

  List<_Step> _steps() {
    final vm = widget.viewModel;
    final others = vm.members.where((m) => m.userId != vm.currentUserId).length + vm.pendingMembers.length;
    final me = vm.members.where((m) => m.userId == vm.currentUserId);
    final temPix = me.isNotEmpty && me.first.temChavePix;
    return [
      _Step(
        'Convide quem vai dividir',
        'Só entra na divisão quem aceitar o convite.',
        'Convidar pessoas',
        LucideIcons.userPlus,
        others > 0,
        widget.onInvite,
      ),
      _Step(
        'Planeje o orçamento',
        'Defina o teto e as reservas. Só vale depois de "Salvar planejamento", na última etapa.',
        'Planejar agora',
        LucideIcons.clipboardList,
        vm.plan?.plano?.orcamentoTotal != null,
        widget.onOpenPlan,
      ),
      _Step(
        'Lance a primeira despesa',
        'Informe o valor total e quem pagou: o app divide e calcula quem deve a quem.',
        'Lançar despesa',
        LucideIcons.plus,
        vm.expenses.isNotEmpty,
        widget.onNewExpense,
      ),
      _Step(
        'Cadastre sua chave Pix',
        'Sem ela, ninguém consegue te pagar pelo app.',
        'Cadastrar Pix',
        LucideIcons.qrCode,
        temPix,
        widget.onSetPix,
      ),
    ];
  }

  Future<void> _hide() async {
    setState(() => _hidden = true);
    await _store.hideFirstSteps(widget.viewModel.currentUserId, widget.viewModel.groupId);
  }

  @override
  Widget build(BuildContext context) {
    final steps = _steps();
    final done = steps.where((s) => s.done).length;
    if (_hidden || done == steps.length) return const SizedBox.shrink();
    final colors = context.colors;
    final nextIndex = steps.indexWhere((s) => !s.done);
    final next = steps[nextIndex];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Primeiros passos',
                  style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text),
                ),
              ),
              Text('$done de ${steps.length}', style: AppTypography.listRowTrailingLegend.on(colors.textMuted)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Siga a ordem e a panela fica pronta pra dividir as contas.',
            style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                Expanded(
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: steps[i].done ? colors.ink : colors.lineStrong,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                if (i != steps.length - 1) const SizedBox(width: 5),
              ],
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < steps.length; i++) _StepRow(index: i + 1, step: steps[i], isNext: i == nextIndex),
          const SizedBox(height: 12),
          AppButton(label: next.action, icon: next.icon, height: 46, onPressed: next.onTap),
          const SizedBox(height: 2),
          Center(
            child: TextButton(
              onPressed: _hide,
              child: Text('Ocultar os primeiros passos', style: AppTypography.listRowSub.on(colors.textMuted)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.index, required this.step, required this.isNext});

  final int index;
  final _Step step;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Widget badge = step.done
        ? Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: colors.ink, shape: BoxShape.circle),
            child: Icon(LucideIcons.check, size: 15, color: colors.textOnInk),
          )
        : Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: isNext ? colors.tonal : colors.surfaceAlt, shape: BoxShape.circle),
            child: Text(
              '$index',
              style: AppTypography.meta.copyWith(fontWeight: FontWeight.w700).on(isNext ? colors.text : colors.textMuted),
            ),
          );
    return InkWell(
      onTap: step.done ? null : step.onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            badge,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      step.title,
                      style: AppTypography.listRowName
                          .copyWith(fontSize: 14, decoration: step.done ? TextDecoration.lineThrough : null)
                          .on(step.done ? colors.textMuted : colors.text),
                    ),
                  ),
                  if (isNext) ...[
                    const SizedBox(height: 2),
                    Text(step.hint, style: AppTypography.body.copyWith(fontSize: 12.5, height: 1.4, color: colors.textBody)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Seu acerto" (teste de usabilidade, 02/11): responde de cara "quanto eu
/// devo e pra quem" com o saldo final, já descontado o que a pessoa pagou.
/// Antes isso ficava no terceiro cartão, misturado às transferências dos
/// outros, e dois de cinco participantes erraram a tarefa. Quem você paga
/// tem o atalho pro Pix dela (a ficha da pessoa mostra e copia a chave).
class _MySettlementCard extends StatelessWidget {
  const _MySettlementCard({required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final debts = viewModel.myDebts;
    final credits = viewModel.myCredits;
    final quite = debts.isEmpty && credits.isEmpty;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Seu acerto', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text)),
          const SizedBox(height: 4),
          Text(
            quite
                ? 'Você está quite nesta panela: não deve nada e ninguém te deve.'
                : 'Já contando o que você pagou e a sua parte em cada despesa.',
            style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
          ),
          for (final t in debts)
            _MySettlementRow(
              text: 'Você deve para ${viewModel.nameFor(t.credorId)}',
              valor: t.valor,
              tone: MoneyTone.pagar,
              action: AppButton(
                label: 'Ver o Pix de ${_firstName(viewModel.nameFor(t.credorId))}',
                icon: LucideIcons.qrCode,
                variant: AppButtonVariant.outline,
                height: 42,
                onPressed: () => showPersonSheet(context, userId: t.credorId, name: viewModel.nameFor(t.credorId)),
              ),
            ),
          for (final t in credits)
            _MySettlementRow(
              text: '${viewModel.nameFor(t.devedorId)} deve para você',
              valor: t.valor,
              tone: MoneyTone.receber,
            ),
        ],
      ),
    );
  }

  static String _firstName(String name) => name.trim().split(RegExp(r'\s+')).first;
}

class _MySettlementRow extends StatelessWidget {
  const _MySettlementRow({required this.text, required this.valor, required this.tone, this.action});

  final String text;
  final double valor;
  final MoneyTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.divider))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(text, style: AppTypography.listRowName.copyWith(fontSize: 14).on(colors.text)),
              ),
              const SizedBox(width: 10),
              MoneyText(valor, size: 17, tone: tone, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          if (action != null) ...[const SizedBox(height: 10), action!],
        ],
      ),
    );
  }
}

class _SuggestedSettlementSection extends StatelessWidget {
  const _SuggestedSettlementSection({required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final transactions = viewModel.transactions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            // Expanded (não Spacer): com fonte larga o título empurrava a
            // contagem pra fora do cartão.
            Expanded(
              child: Text(
                'Acerto sugerido',
                style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              transactions.length == 1 ? '1 transferência' : '${transactions.length} transferências',
              style: AppTypography.listRowTrailingLegend.on(colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          viewModel.isFinalized
              ? 'O que ainda falta acertar entre vocês.'
              : 'O mínimo de transferências para zerar a panela, sem esperar encerrar.',
          style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
        ),
        if (transactions.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              'Tudo certo por aqui. Ninguém deve nada no momento.',
              style: AppTypography.body.copyWith(fontSize: 12.5, color: colors.textMuted),
            ),
          )
        else
          for (final t in transactions)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.divider)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            viewModel.nameFor(t.devedorId),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.listRowName
                                .copyWith(fontSize: 13.5)
                                .on(
                                  _partyColor(
                                    colors,
                                    isCurrentUser: t.devedorId == viewModel.currentUserId,
                                    isDevedor: true,
                                  ),
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(LucideIcons.arrowRight, size: 14, color: colors.textMuted),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            viewModel.nameFor(t.credorId),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.listRowName
                                .copyWith(fontSize: 13.5)
                                .on(
                                  _partyColor(
                                    colors,
                                    isCurrentUser: t.credorId == viewModel.currentUserId,
                                    isDevedor: false,
                                  ),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  MoneyText(
                    t.valor,
                    size: 14.5,
                    tone: MoneyTone.neutral,
                    style: TextStyle(color: _transactionColor(colors, t)),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  /// Só o lado "Você" da transação ganha cor semântica — o outro nome fica
  /// neutro (ver `Panela Redesenho.dc.html#1b`: "Leonardo → Você" tem
  /// "Leonardo" em cor normal e só "Você" em verde).
  Color _partyColor(AppColors colors, {required bool isCurrentUser, required bool isDevedor}) {
    if (!isCurrentUser) return colors.text;
    return isDevedor ? colors.pagar : colors.receber;
  }

  Color _transactionColor(AppColors colors, SimplifiedTransaction t) {
    if (t.credorId == viewModel.currentUserId) return colors.receber;
    if (t.devedorId == viewModel.currentUserId) return colors.pagar;
    return colors.textBody;
  }
}
