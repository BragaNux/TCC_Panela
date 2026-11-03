import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/group_avatar.dart';
import '../../../profile/presentation/widgets/photo_cropper.dart';
import '../viewmodels/group_detail_viewmodel.dart';

/// "Editar panela" (autor, 31/10: foto do grupo e mais edições): foto com
/// recorte, nome e descrição. A foto grava na hora (como a do perfil); nome
/// e descrição no "Salvar". Devolve `true` se algo mudou.
Future<bool?> showEditGroupSheet(BuildContext context, GroupDetailViewModel viewModel) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    builder: (_) => _EditGroupSheet(viewModel: viewModel),
  );
}

class _EditGroupSheet extends StatefulWidget {
  const _EditGroupSheet({required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  State<_EditGroupSheet> createState() => _EditGroupSheetState();
}

class _EditGroupSheetState extends State<_EditGroupSheet> {
  late final _nome = TextEditingController(text: widget.viewModel.group?.nome ?? '');
  late final _descricao = TextEditingController(text: widget.viewModel.group?.descricao ?? '');
  String? _nomeError;
  bool _saving = false;
  bool _photoBusy = false;
  bool _changed = false;

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    XFile? file;
    try {
      file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1024);
    } catch (_) {
      AppSnackBar.showOn(messenger, 'Não foi possível abrir a galeria.', tone: SnackTone.error);
      return;
    }
    if (file == null) return;
    final picked = await file.readAsBytes();
    if (!mounted) return;
    final bytes = await showPhotoCropper(context, picked);
    if (bytes == null || !mounted) return;
    setState(() => _photoBusy = true);
    final error = await widget.viewModel.uploadPhoto(bytes);
    if (!mounted) return;
    setState(() => _photoBusy = false);
    if (error == null) {
      _changed = true;
      AppSnackBar.showOn(messenger, 'Foto da panela atualizada.', tone: SnackTone.success);
    } else {
      AppSnackBar.showOn(messenger, error, tone: SnackTone.error);
    }
  }

  Future<void> _removePhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _photoBusy = true);
    final error = await widget.viewModel.removePhoto();
    if (!mounted) return;
    setState(() => _photoBusy = false);
    if (error == null) {
      _changed = true;
    } else {
      AppSnackBar.showOn(messenger, error, tone: SnackTone.error);
    }
  }

  Future<void> _save() async {
    final nome = _nome.text.trim();
    if (nome.isEmpty) {
      setState(() => _nomeError = 'Dê um nome pra panela.');
      return;
    }
    final g = widget.viewModel.group;
    final descricao = _descricao.text.trim();
    if (g != null && g.nome == nome && g.descricao.trim() == descricao) {
      Navigator.of(context).pop(_changed);
      return;
    }
    setState(() {
      _nomeError = null;
      _saving = true;
    });
    final error = await widget.viewModel.updateInfo(nome: nome, descricao: descricao);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _nomeError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final group = widget.viewModel.group;
    final hasPhoto = group?.fotoUrl != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 10, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: colors.lineStrong, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 18),
              Text('Editar panela', style: AppTypography.screenTitle.on(colors.text)),
              const SizedBox(height: 16),
              Row(
                children: [
                  GestureDetector(
                    onTap: _photoBusy ? null : _pickPhoto,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        GroupAvatar(
                          fotoUrl: group?.fotoUrl,
                          size: 76,
                          radius: 22,
                          backgroundColor: colors.surfaceAlt,
                          iconColor: colors.textBody,
                        ),
                        if (_photoBusy)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              alignment: Alignment.center,
                              child: const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              ),
                            ),
                          ),
                        Positioned(
                          right: -4,
                          bottom: -4,
                          child: Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.ink,
                              shape: BoxShape.circle,
                              border: Border.all(color: colors.surface, width: 2),
                            ),
                            child: const Icon(LucideIcons.camera, size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Foto da panela', style: AppTypography.listRowName.on(colors.text)),
                        const SizedBox(height: 2),
                        Text(
                          'Aparece pra todo mundo da panela, nas listas e no topo.',
                          style: AppTypography.listRowSub.on(colors.textMuted),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _SmallAction(
                              icon: LucideIcons.imagePlus,
                              label: hasPhoto ? 'Trocar' : 'Escolher foto',
                              onTap: _photoBusy ? null : _pickPhoto,
                            ),
                            if (hasPhoto)
                              _SmallAction(
                                icon: LucideIcons.trash2,
                                label: 'Remover',
                                danger: true,
                                onTap: _photoBusy ? null : _removePhoto,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AppInput(
                label: 'Nome',
                controller: _nome,
                errorText: _nomeError,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 14),
              AppInput(
                label: 'Descrição (opcional)',
                controller: _descricao,
                hint: 'Ex.: viagem de 3 amigos, 2 diárias',
                helperText: 'A IA usa isso pra sugerir reservas e resumir a panela',
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 20),
              AppButton(label: 'Salvar', height: 50, loading: _saving, onPressed: _saving ? null : _save),
              const SizedBox(height: 10),
              AppButton(
                label: 'Cancelar',
                variant: AppButtonVariant.outline,
                height: 46,
                onPressed: _saving ? null : () => Navigator.of(context).pop(_changed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({required this.icon, required this.label, required this.onTap, this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = danger ? colors.pagar : colors.text;
    return Material(
      color: danger ? colors.pagarBg : colors.surfaceAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
              Text(label, style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(fg)),
            ],
          ),
        ),
      ),
    );
  }
}
