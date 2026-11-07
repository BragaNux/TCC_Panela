import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/bottom_bar_safe_area.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/disabled_reason.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../../core/widgets/step_progress.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../friends/presentation/widgets/send_invite_dialog.dart';
import '../../../onboarding/guide/guide.dart';
import '../viewmodels/create_group_viewmodel.dart';
import '../widgets/create_group_description_card.dart';
import '../widgets/create_group_header.dart';
import '../widgets/create_group_people_card.dart';
import '../widgets/discard_draft_dialog.dart';
import 'group_detail_screen.dart';

/// "Nova panela" (1h) — rota modal (`fullscreenDialog`) aberta pelo botão
/// central "+" da barra de abas (no app RN antigo isso era uma aba, o que
/// mantinha o ícone "selecionado" pra sempre; o handoff pede rota modal).
///
/// Em 3 etapas (pedido do autor, 29/10: guiar a pessoa por um caminho só):
/// **A panela** (nome no cabeçalho + do que se trata) → **Quem participa** →
/// **Pronto**, com o resumo e a escolha entre abrir e já planejar (cai direto
/// no passo a passo do planejamento) ou só abrir.
///
/// Ao abrir a panela com sucesso, **substitui** a própria rota pela
/// `GroupDetailScreen` da panela criada (voltar de lá cai no `RootShell`,
/// não reabre o formulário) e completa a rota modal com `true` — é isso que
/// `RootShell` espera pra mandar a aba "Panelas" recarregar.
class CreateGroupScreen extends StatelessWidget {
  const CreateGroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CreateGroupViewModel(),
      child: const _CreateGroupBody(),
    );
  }
}

class _CreateGroupBody extends StatefulWidget {
  const _CreateGroupBody();

  @override
  State<_CreateGroupBody> createState() => _CreateGroupBodyState();
}

class _CreateGroupBodyState extends State<_CreateGroupBody> {
  static const _steps = ['A panela', 'Quem participa', 'Pronto'];

  final _nameController = TextEditingController();
  final _descricaoController = TextEditingController();
  int _step = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  Future<void> _submit(CreateGroupViewModel viewModel, {required bool planNow}) async {
    final invitedCount = viewModel.selectedCount;
    final group = await viewModel.submit();
    if (group == null || !mounted) return;

    if (invitedCount > 0) {
      // O backend manda convite (membro `Pending`) pra cada id selecionado —
      // a aba "Pessoas" mostra esses convites como pendentes, e o aviso
      // reforça que a seleção não se perdeu.
      final label = invitedCount == 1 ? '1 convite enviado' : '$invitedCount convites enviados';
      AppSnackBar.show(context, 'Panela aberta. $label. Cada pessoa entra quando aceitar.', tone: SnackTone.success);
    }

    // "Abrir e planejar agora": quem abre o planejamento é a própria panela,
    // pelo mesmo caminho do cartão do Resumo, que recarrega ao voltar (antes
    // a panela seguia mostrando "Planejar esta panela" depois de salvar).
    Navigator.of(context).pushReplacement<void, bool>(
      MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: group.id, planOnOpen: planNow)),
      result: true,
    );
  }

  Future<void> _inviteByEmail(CreateGroupViewModel viewModel) async {
    final sent = await showSendInviteDialog(
      context,
      onSend: viewModel.sendFriendInvite,
      description: 'Isto envia um convite de amizade pelo e-mail cadastrado no Panela. '
          'Quando a pessoa aceitar, ela aparece nesta lista para entrar na panela.',
    );
    if (!mounted || sent == null) return;
    if (sent == InviteOutcome.accepted) {
      // Já são amigos: entra na lista pra marcar agora.
      viewModel.loadFriends();
      AppSnackBar.show(context, 'Convite aceito. A pessoa já aparece na lista.', tone: SnackTone.success);
    } else {
      AppSnackBar.show(
        context,
        'Convite de amizade enviado. Assim que for aceito, a pessoa aparece na lista.',
        tone: SnackTone.success,
      );
    }
  }

  /// Voltar/"x": etapa anterior; na primeira, sai (perguntando se já há algo
  /// preenchido, M6 do piloto). O `pushReplacement` do sucesso não passa aqui.
  Future<void> _back(CreateGroupViewModel viewModel) async {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    if (viewModel.hasUnsavedInput) {
      final discard = await confirmDiscardDraft(context, title: 'Descartar a panela?');
      if (!discard || !mounted) return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final viewModel = context.watch<CreateGroupViewModel>();
    final user = context.read<AuthViewModel>().user;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back(viewModel);
      },
      child: Scaffold(
        backgroundColor: colors.paper,
        resizeToAvoidBottomInset: true,
        body: InkHeaderLayout(
          header: CreateGroupHeader(
            nameController: _nameController,
            onNameChanged: viewModel.setNome,
            onClose: () => _back(viewModel),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 18, AppSpacing.lg, 24),
            children: [
              StepProgress(steps: _steps, current: _step),
              const SizedBox(height: 18),
              ...switch (_step) {
                0 => [
                    _StepIntro(
                      title: 'Dê um nome e conte do que se trata',
                      text: 'O nome vai no campo escuro lá em cima.',
                    ),
                    const SizedBox(height: 14),
                    GuideTarget(
                      id: 'create.description',
                      child: CreateGroupDescriptionCard(
                        controller: _descricaoController,
                        onChanged: viewModel.setDescricao,
                      ),
                    ),
                  ],
                1 => [
                    GuideTarget(
                      id: 'create.people',
                      child: CreateGroupPeopleCard(
                        viewModel: viewModel,
                        currentUserName: user?.nome ?? 'Você',
                        currentUserId: user?.id,
                        onInviteByEmail: () => _inviteByEmail(viewModel),
                      ),
                    ),
                  ],
                _ => [
                    _StepIntro(
                      title: 'Tudo pronto',
                      text: 'Confira e abra a panela. Se já sabe quanto vai gastar, dá pra planejar o '
                          'orçamento agora; senão, faz depois pelo Resumo.',
                    ),
                    const SizedBox(height: 14),
                    GuideTarget(
                      id: 'create.review',
                      child: _ReviewCard(
                        viewModel: viewModel,
                        onEditAbout: () => _goTo(0),
                        onEditPeople: () => _goTo(1),
                      ),
                    ),
                  ],
              },
              if (viewModel.submitError != null) ...[
                const SizedBox(height: 14),
                Text(viewModel.submitError!, style: AppTypography.listRowSub.on(colors.pagar)),
              ],
            ],
          ),
        ),
        bottomNavigationBar: _Footer(
          step: _step,
          lastStep: _steps.length - 1,
          summary: viewModel.summaryLabel,
          split: viewModel.splitLabel,
          disabledReason: viewModel.disabledReason,
          canContinue: viewModel.nome.trim().isNotEmpty,
          loading: viewModel.submitting,
          onBack: () => _back(viewModel),
          onNext: () => _goTo(_step + 1),
          onOpen: () => _submit(viewModel, planNow: false),
          onOpenAndPlan: () => _submit(viewModel, planNow: true),
        ),
      ),
    );
  }
}

class _StepIntro extends StatelessWidget {
  const _StepIntro({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text)),
        const SizedBox(height: 3),
        Text(text, style: AppTypography.body.copyWith(fontSize: 13, height: 1.35, color: colors.textBody)),
      ],
    );
  }
}

/// Resumo antes de abrir: nome, descrição e quem foi convidado, cada bloco
/// tocável pra voltar à etapa dele.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.viewModel, required this.onEditAbout, required this.onEditPeople});

  final CreateGroupViewModel viewModel;
  final VoidCallback onEditAbout;
  final VoidCallback onEditPeople;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = viewModel.friends.where((f) => viewModel.isSelected(f.id)).map((f) => f.nome).toList();
    final descricao = viewModel.descricao.trim();

    Widget block({required String label, required String value, required VoidCallback onTap, bool muted = false}) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTypography.listRowSub.on(colors.textMuted)),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: AppTypography.body.copyWith(
                        fontSize: 14,
                        height: 1.35,
                        color: muted ? colors.textMuted : colors.text,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(LucideIcons.pencil, size: 15, color: colors.textMuted),
            ],
          ),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          block(label: 'Nome', value: viewModel.nome.trim(), onTap: onEditAbout),
          Divider(height: 1, color: colors.divider),
          block(
            label: 'Do que se trata',
            value: descricao.isEmpty ? 'Sem descrição' : descricao,
            muted: descricao.isEmpty,
            onTap: onEditAbout,
          ),
          Divider(height: 1, color: colors.divider),
          block(
            label: 'Convidados',
            value: selected.isEmpty ? 'Só você por enquanto' : selected.join(', '),
            muted: selected.isEmpty,
            onTap: onEditPeople,
          ),
        ],
      ),
    );
  }
}

/// Rodapé fixo: a linha de resumo ("Você + 2 pessoas" · "divisão igual entre
/// 3") e os botões da etapa. Na última: "Abrir e planejar agora" (leva ao
/// passo a passo do planejamento) e "Só abrir a panela".
class _Footer extends StatelessWidget {
  const _Footer({
    required this.step,
    required this.lastStep,
    required this.summary,
    required this.split,
    required this.disabledReason,
    required this.canContinue,
    required this.loading,
    required this.onBack,
    required this.onNext,
    required this.onOpen,
    required this.onOpenAndPlan,
  });

  final int step;
  final int lastStep;
  final String summary;
  final String split;
  final String? disabledReason;
  final bool canContinue;
  final bool loading;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onOpen;
  final VoidCallback onOpenAndPlan;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final last = step == lastStep;

    return DecoratedBox(
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
      child: BottomBarSafeArea(
        minimum: 30,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 14, AppSpacing.lg, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (step > 0) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.metaSmall.copyWith(fontSize: 12).on(colors.textMuted),
                      ),
                    ),
                    if (split.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      Text(
                        split,
                        style: AppTypography.moneyList
                            .copyWith(fontSize: 12, fontWeight: FontWeight.w600)
                            .on(colors.textMuted),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 11),
              ],
              if (step == 0) DisabledReason(reason: disabledReason),
              // Na última etapa o guia destaca os dois caminhos juntos
              // ("Abrir e planejar agora" e "Só abrir a panela").
              if (last) GuideTarget(id: 'create.openAndPlan', child: _buttons()) else _buttons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buttons() {
    final last = step == lastStep;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (step > 0) ...[
              AppButton(
                label: 'Voltar',
                icon: LucideIcons.arrowLeft,
                variant: AppButtonVariant.outline,
                expand: false,
                height: 52,
                onPressed: loading ? null : onBack,
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: last
                  ? AppButton(
                      label: 'Abrir e planejar agora',
                      icon: LucideIcons.calendarDays,
                      height: 52,
                      loading: loading,
                      onPressed: loading ? null : onOpenAndPlan,
                    )
                  : GuideTarget(
                      // Um id por etapa: o guia sabe em qual "Continuar" está.
                      id: 'create.continue.$step',
                      child: AppButton(
                        label: 'Continuar',
                        icon: LucideIcons.arrowRight,
                        height: 52,
                        onPressed: canContinue ? onNext : null,
                      ),
                    ),
            ),
          ],
        ),
        if (last) ...[
          const SizedBox(height: 10),
          AppButton(
            label: 'Só abrir a panela',
            icon: LucideIcons.cookingPot,
            variant: AppButtonVariant.outline,
            height: 48,
            onPressed: loading ? null : onOpen,
          ),
        ],
      ],
    );
  }
}
