import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/utils/pix_key.dart';
import '../../../../core/widgets/app_input.dart';
import '../viewmodels/profile_viewmodel.dart';

/// Diálogos simples de edição de perfil (mesmo padrão de
/// `send_invite_dialog.dart` em Amigos, não telas cheias) — todos chamam
/// [ProfileViewModel] e devolvem `true` quando a ação teve sucesso, pra
/// quem chamou mostrar um `SnackBar` de confirmação.

/// "Nome e e-mail": só o nome é editável (`UpdateProfileDto` exige `nome`
/// sempre, então reenviamos [currentChavePix] sem alteração).
Future<bool?> showEditNameDialog(
  BuildContext context,
  ProfileViewModel viewModel, {
  required String currentNome,
  required String email,
  String? currentChavePix,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _EditNameDialog(
      viewModel: viewModel,
      currentNome: currentNome,
      email: email,
      currentChavePix: currentChavePix,
    ),
  );
}

/// Chave Pix: reenvia [currentNome] sem alteração pelo mesmo motivo acima.
Future<bool?> showEditPixDialog(
  BuildContext context,
  ProfileViewModel viewModel, {
  required String currentNome,
  String? currentChavePix,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _EditPixDialog(viewModel: viewModel, currentNome: currentNome, currentChavePix: currentChavePix),
  );
}

/// "Sair da conta?" — o botão "Sair" do header deslogava direto (achado do
/// piloto). Devolve `true` quando a pessoa confirma.
Future<bool?> showConfirmLogoutDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      return _DialogShell(
        icon: LucideIcons.logOut,
        title: 'Sair da conta?',
        iconBackground: colors.pagarBg,
        iconColor: colors.pagar,
        children: [
          Text(
            'Você vai precisar entrar de novo com e-mail e senha. Suas panelas e despesas continuam salvas.',
            style: AppTypography.body.on(colors.textBody),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Cancelar',
                  variant: AppButtonVariant.outline,
                  height: 48,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Sair',
                  variant: AppButtonVariant.dangerSolid,
                  height: 48,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

Future<bool?> showEditPasswordDialog(BuildContext context, ProfileViewModel viewModel) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _EditPasswordDialog(viewModel: viewModel),
  );
}

class _DialogShell extends StatelessWidget {
  const _DialogShell({
    required this.icon,
    required this.title,
    required this.children,
    this.iconBackground,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  /// Padrão `receberBg`/`receber` (editar dado); o "Sair" usa o tom `pagar`.
  final Color? iconBackground;
  final Color? iconColor;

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
                  decoration: BoxDecoration(color: iconBackground ?? colors.receberBg, borderRadius: BorderRadius.circular(11)),
                  child: Icon(icon, size: 17, color: iconColor ?? colors.receber),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DialogActions extends StatelessWidget {
  const _DialogActions({required this.loading, required this.onSave, this.saveLabel = 'Salvar'});

  final bool loading;
  final VoidCallback? onSave;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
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
            label: saveLabel,
            height: 48,
            loading: loading,
            onPressed: loading || onSave == null ? null : onSave,
          ),
        ),
      ],
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({
    required this.viewModel,
    required this.currentNome,
    required this.email,
    this.currentChavePix,
  });

  final ProfileViewModel viewModel;
  final String currentNome;
  final String email;
  final String? currentChavePix;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final _nomeController = TextEditingController(text: widget.currentNome);
  String? _localError;

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final nome = _nomeController.text.trim();
    if (nome.isEmpty) {
      setState(() => _localError = 'Informe um nome.');
      return;
    }
    setState(() => _localError = null);

    final ok = await widget.viewModel.updateProfile(nome: nome, chavePix: widget.currentChavePix);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _localError = widget.viewModel.profileError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.viewModel.savingProfile;

    return _DialogShell(
      icon: LucideIcons.user,
      title: 'Nome e e-mail',
      children: [
        AppInput(
          label: 'Nome completo',
          controller: _nomeController,
          prefixIcon: LucideIcons.user,
          errorText: _localError,
        ),
        const SizedBox(height: 14),
        AppInput(
          label: 'E-mail',
          controller: TextEditingController(text: widget.email),
          prefixIcon: LucideIcons.mail,
          helperText: 'O e-mail não pode ser alterado',
          enabled: false,
        ),
        const SizedBox(height: 18),
        _DialogActions(loading: loading, onSave: _submit),
      ],
    );
  }
}

class _EditPixDialog extends StatefulWidget {
  const _EditPixDialog({required this.viewModel, required this.currentNome, this.currentChavePix});

  final ProfileViewModel viewModel;
  final String currentNome;
  final String? currentChavePix;

  @override
  State<_EditPixDialog> createState() => _EditPixDialogState();
}

class _EditPixDialogState extends State<_EditPixDialog> {
  late final _chaveController = TextEditingController(text: widget.currentChavePix ?? '');
  String? _localError;

  @override
  void dispose() {
    _chaveController.dispose();
    super.dispose();
  }

  /// Validação ao vivo (HE03): tipo detectado + motivo do bloqueio.
  PixKeyCheck get _check => checkPixKey(_chaveController.text);

  Future<void> _submit() async {
    final check = _check;
    if (!check.isValid) return;
    setState(() => _localError = null);

    // Salva na forma canônica (CPF só dígitos, telefone +55DD…, e-mail
    // minúsculo) — é o que vai no BR Code que os amigos copiam.
    final ok = await widget.viewModel.updateProfile(
      nome: widget.currentNome,
      chavePix: check.isEmpty ? null : check.normalized,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _localError = widget.viewModel.profileError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.viewModel.savingProfile;
    final check = _check;
    final colors = context.colors;

    // Inválida sem tipo reconhecido: só o motivo (abaixo), sem helper.
    final String? helper;
    if (check.isEmpty) {
      helper = (widget.currentChavePix ?? '').trim().isEmpty
          ? 'É por aqui que seus amigos te pagam'
          : 'Deixe em branco para remover a chave';
    } else {
      helper = check.detectedLabel;
    }

    return _DialogShell(
      icon: LucideIcons.qrCode,
      title: 'Sua chave Pix',
      children: [
        AppInput(
          label: 'Chave Pix',
          controller: _chaveController,
          prefixIcon: LucideIcons.qrCode,
          hint: 'E-mail, telefone, CPF, CNPJ ou aleatória',
          // Sem `errorText` pro inválido: a borda vermelha a cada letra
          // digitada assusta — o motivo aparece em texto abaixo.
          errorText: _localError,
          helperText: _localError == null ? helper : null,
          onChanged: (_) => setState(() => _localError = null),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        if (!check.isValid) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(LucideIcons.circleAlert, size: 14, color: colors.pagar),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  check.error!,
                  style: AppTypography.body.copyWith(fontSize: 12.5, height: 1.35).on(colors.pagar),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        _DialogActions(loading: loading, onSave: check.isValid ? _submit : null),
      ],
    );
  }
}

class _EditPasswordDialog extends StatefulWidget {
  const _EditPasswordDialog({required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  State<_EditPasswordDialog> createState() => _EditPasswordDialogState();
}

class _EditPasswordDialogState extends State<_EditPasswordDialog> {
  final _atualController = TextEditingController();
  final _novaController = TextEditingController();
  final _confirmarController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _atualController.dispose();
    _novaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final atual = _atualController.text;
    final nova = _novaController.text;
    final confirmar = _confirmarController.text;

    if (atual.length < 6 || nova.length < 6) {
      setState(() => _localError = 'A senha precisa ter no mínimo 6 caracteres.');
      return;
    }
    if (nova != confirmar) {
      setState(() => _localError = 'A confirmação não bate com a nova senha.');
      return;
    }
    setState(() => _localError = null);

    final ok = await widget.viewModel.updatePassword(senhaAtual: atual, novaSenha: nova);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _localError = widget.viewModel.passwordError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.viewModel.savingPassword;

    return _DialogShell(
      icon: LucideIcons.lock,
      title: 'Trocar senha',
      children: [
        AppInput(
          label: 'Senha atual',
          controller: _atualController,
          obscureText: true,
          prefixIcon: LucideIcons.lock,
        ),
        const SizedBox(height: 14),
        AppInput(
          label: 'Nova senha',
          controller: _novaController,
          obscureText: true,
          prefixIcon: LucideIcons.lock,
        ),
        const SizedBox(height: 14),
        AppInput(
          label: 'Confirmar nova senha',
          controller: _confirmarController,
          obscureText: true,
          prefixIcon: LucideIcons.lock,
          errorText: _localError,
        ),
        const SizedBox(height: 18),
        _DialogActions(loading: loading, onSave: _submit, saveLabel: 'Trocar senha'),
      ],
    );
  }
}
