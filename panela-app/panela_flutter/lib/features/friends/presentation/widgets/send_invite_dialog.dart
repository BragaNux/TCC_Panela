import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../viewmodels/friends_viewmodel.dart';

/// Diálogo simples pra enviar um convite de amizade por e-mail (botão
/// `user-plus` do header de 1e) — `POST /api/friends/send-request` via
/// [FriendsViewModel.sendInvite]. Devolve `true` se o convite foi enviado
/// com sucesso (pra a tela mostrar um `SnackBar` de confirmação).
Future<bool?> showSendInviteDialog(BuildContext context, FriendsViewModel viewModel) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _SendInviteDialog(viewModel: viewModel),
  );
}

class _SendInviteDialog extends StatefulWidget {
  const _SendInviteDialog({required this.viewModel});

  final FriendsViewModel viewModel;

  @override
  State<_SendInviteDialog> createState() => _SendInviteDialogState();
}

class _SendInviteDialogState extends State<_SendInviteDialog> {
  final _emailController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _localError = 'Informe um e-mail válido.');
      return;
    }
    setState(() => _localError = null);

    final ok = await widget.viewModel.sendInvite(email);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _localError = widget.viewModel.inviteError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final loading = widget.viewModel.sendingInvite;
    final error = _localError;

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.receberBg, borderRadius: BorderRadius.circular(11)),
                  child: Icon(LucideIcons.userPlus, size: 17, color: colors.receber),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Convidar amigo',
                    style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Envie um convite pelo e-mail cadastrado no Panela.',
              style: AppTypography.body.copyWith(fontSize: 12.5).on(colors.textMuted),
            ),
            const SizedBox(height: 16),
            AppInput(
              label: 'E-mail',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: LucideIcons.mail,
              hint: 'amigo@email.com',
              errorText: error,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancelar',
                    variant: AppButtonVariant.outline,
                    height: 48,
                    onPressed: loading ? null : () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: 'Enviar convite',
                    height: 48,
                    loading: loading,
                    onPressed: loading ? null : _submit,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
