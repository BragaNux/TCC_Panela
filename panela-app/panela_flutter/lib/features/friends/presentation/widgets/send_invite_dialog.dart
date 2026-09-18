import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';

/// Envia o convite de amizade pro e-mail digitado. Devolve `null` em sucesso
/// ou a mensagem de erro pronta pra mostrar no diálogo (ex: e-mail não
/// cadastrado, já são amigos — `ApiException.message`).
typedef SendInviteHandler = Future<String?> Function(String email);

/// Diálogo simples pra enviar um convite de amizade por e-mail
/// (`POST /api/friends/send-request`). Usado pelo botão `user-plus` do
/// header de 1e (Amigos) e pelo rodapé "Convidar por e-mail" de 1h (Nova
/// panela) — por isso não depende de nenhum viewmodel específico, só do
/// [onSend]. Devolve `true` se o convite foi enviado com sucesso (pra a
/// tela mostrar um `SnackBar` de confirmação).
///
/// [description] permite trocar o texto de ajuda — em 1h precisa deixar
/// claro que é convite de **amizade**, não entrada direta na panela.
Future<bool?> showSendInviteDialog(
  BuildContext context, {
  required SendInviteHandler onSend,
  String description = 'Envie um convite pelo e-mail cadastrado no Panela.',
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _SendInviteDialog(onSend: onSend, description: description),
  );
}

class _SendInviteDialog extends StatefulWidget {
  const _SendInviteDialog({required this.onSend, required this.description});

  final SendInviteHandler onSend;
  final String description;

  @override
  State<_SendInviteDialog> createState() => _SendInviteDialogState();
}

class _SendInviteDialogState extends State<_SendInviteDialog> {
  final _emailController = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Informe um e-mail válido.');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });

    final error = await widget.onSend(email);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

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
              widget.description,
              style: AppTypography.body.copyWith(fontSize: 12.5).on(colors.textMuted),
            ),
            const SizedBox(height: 16),
            AppInput(
              label: 'E-mail',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: LucideIcons.mail,
              hint: 'amigo@email.com',
              errorText: _error,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancelar',
                    variant: AppButtonVariant.outline,
                    height: 48,
                    onPressed: _loading ? null : () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: 'Enviar convite',
                    height: 48,
                    loading: _loading,
                    onPressed: _loading ? null : _submit,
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
