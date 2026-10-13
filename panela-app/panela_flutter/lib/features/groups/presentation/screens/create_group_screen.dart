import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/disabled_reason.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../friends/presentation/widgets/send_invite_dialog.dart';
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
  final _nameController = TextEditingController();
  final _descricaoController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _submit(CreateGroupViewModel viewModel) async {
    final invitedCount = viewModel.selectedCount;
    final group = await viewModel.submit();
    if (group == null || !mounted) return;

    if (invitedCount > 0) {
      // O backend manda convite (membro `Pending`) pra cada id selecionado —
      // a aba "Pessoas" mostra esses convites como pendentes, e o aviso
      // reforça que a seleção não se perdeu.
      final label = invitedCount == 1 ? '1 convite enviado' : '$invitedCount convites enviados';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Panela aberta. $label — cada pessoa entra quando aceitar.')),
      );
    }

    Navigator.of(context).pushReplacement<void, bool>(
      MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: group.id)),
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
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Convite de amizade enviado. Assim que for aceito, a pessoa aparece na lista.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final viewModel = context.watch<CreateGroupViewModel>();
    final user = context.read<AuthViewModel>().user;

    // M6 do piloto: BACK/"x" com nome, descrição ou alguém marcado pergunta
    // antes de descartar. O `pushReplacement` do sucesso não passa por aqui.
    return PopScope(
      canPop: !viewModel.hasUnsavedInput,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirmDiscardDraft(context, title: 'Descartar a panela?');
        if (discard && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: colors.paper,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CreateGroupHeader(
                nameController: _nameController,
                onNameChanged: viewModel.setNome,
                onClose: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 18, AppSpacing.lg, 24),
                  children: [
                    CreateGroupDescriptionCard(
                      controller: _descricaoController,
                      onChanged: viewModel.setDescricao,
                    ),
                    const SizedBox(height: 14),
                    CreateGroupPeopleCard(
                      viewModel: viewModel,
                      currentUserName: user?.nome ?? 'Você',
                      onInviteByEmail: () => _inviteByEmail(viewModel),
                    ),
                    if (viewModel.submitError != null) ...[
                      const SizedBox(height: 14),
                      Text(viewModel.submitError!, style: AppTypography.listRowSub.on(colors.pagar)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _Footer(
          summary: viewModel.summaryLabel,
          split: viewModel.splitLabel,
          enabled: viewModel.canSubmit,
          disabledReason: viewModel.disabledReason,
          loading: viewModel.submitting,
          onPressed: () => _submit(viewModel),
        ),
      ),
    );
  }
}

/// Rodapé fixo: linha de resumo ("Você + 2 pessoas" · "divisão igual entre
/// 3") e o botão `ink` 52 "Abrir panela" com `cooking-pot`.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.summary,
    required this.split,
    required this.enabled,
    this.disabledReason,
    required this.loading,
    required this.onPressed,
  });

  final String summary;
  final String split;
  final bool enabled;
  final String? disabledReason;
  final bool loading;
  final VoidCallback onPressed;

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metaSmall.copyWith(fontSize: 12).on(colors.textMuted),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    split,
                    style: AppTypography.moneyList
                        .copyWith(fontSize: 12, fontWeight: FontWeight.w600)
                        .on(colors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              DisabledReason(reason: disabledReason),
              AppButton(
                label: 'Abrir panela',
                icon: LucideIcons.cookingPot,
                variant: AppButtonVariant.dark,
                height: 52,
                loading: loading,
                onPressed: enabled ? onPressed : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
