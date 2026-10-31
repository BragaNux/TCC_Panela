import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_input_formatter.dart';
import '../../../groups/data/group_models.dart';
import '../../data/plan_models.dart';
import '../viewmodels/plan_viewmodel.dart';
import 'plan_format.dart';

/// Diálogo de reserva do passo a passo (mesmo padrão de `profile_dialogs.dart`: `Dialog`
/// radius 16, ícone em `receberBg`, `AppInput`s, Cancelar/Salvar). Todos
/// chamam o [PlanViewModel] e devolvem `true` quando algo foi gravado.

/// "Envelope": novo (`item == null`) ou editar/excluir um existente.
Future<bool?> showPlanItemDialog(BuildContext context, PlanViewModel viewModel, {PlanItem? item}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _PlanItemDialog(
      members: viewModel.members,
      currentUserId: viewModel.currentUserId,
      item: item,
      onSave: (input) => item == null ? viewModel.addItem(input) : viewModel.editItem(item.id, input),
      onDelete: item == null ? null : () => viewModel.removeItem(item.id),
    ),
  );
}

/// Reserva nova fora do Planejar (Nova despesa): mesmo diálogo, já com o
/// que a pessoa digitou na despesa. [onSave] grava e devolve `null` ou o erro.
Future<bool?> showNewReservaDialog(
  BuildContext context, {
  required List<GroupMember> members,
  required String currentUserId,
  required Future<String?> Function(PlanItemInput input) onSave,
  String? initialDescricao,
  String? initialCategoria,
  double? initialValor,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _PlanItemDialog(
      members: members,
      currentUserId: currentUserId,
      onSave: onSave,
      initialDescricao: initialDescricao,
      initialCategoria: initialCategoria,
      initialValor: initialValor,
    ),
  );
}

class _DialogShell extends StatelessWidget {
  const _DialogShell({required this.icon, required this.title, required this.children});

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      // O diálogo de item (7 chips de categoria + membros) pode passar da
      // altura da tela em celular pequeno — rola em vez de estourar.
      child: SingleChildScrollView(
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
                    child: Icon(icon, size: 17, color: colors.receber),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text))),
                ],
              ),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogActions extends StatelessWidget {
  const _DialogActions({required this.loading, required this.onSave, this.saveLabel = 'Salvar'});

  final bool loading;
  final VoidCallback onSave;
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
          child: AppButton(label: saveLabel, height: 48, loading: loading, onPressed: loading ? null : onSave),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Text(
      text,
      style: AppTypography.meta.copyWith(fontSize: 12, fontWeight: FontWeight.w600).on(colors.textBody),
    );
  }
}

/// Chip selecionável (34 de altura, radius 10, `surfaceAlt`/`receberBg`) —
/// mesmo desenho dos chips de categoria de "Nova despesa" (1c).
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active, required this.onTap, this.icon, this.leading});

  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = active ? colors.receber : colors.textBody;

    return Material(
      color: active ? colors.receberBg : colors.surfaceAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        // Sem `alignment` de propósito: dentro de um `Wrap` as constraints
        // são limitadas, e um `Container` com `alignment` se expande até a
        // largura toda (o chip de 1c só não faz isso porque mora numa `Row`,
        // que dá largura ilimitada no eixo principal).
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 6)],
              if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 6)],
              Text(label, style: AppTypography.listRowTrailingLegend.copyWith(fontWeight: FontWeight.w600).on(fg)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Envelope ------------------------------------------------------------------

class _PlanItemDialog extends StatefulWidget {
  const _PlanItemDialog({
    required this.members,
    required this.currentUserId,
    required this.onSave,
    this.onDelete,
    this.item,
    this.initialDescricao,
    this.initialCategoria,
    this.initialValor,
  });

  final List<GroupMember> members;
  final String currentUserId;
  final Future<String?> Function(PlanItemInput input) onSave;
  final Future<String?> Function()? onDelete;
  final PlanItem? item;
  final String? initialDescricao;
  final String? initialCategoria;
  final double? initialValor;

  @override
  State<_PlanItemDialog> createState() => _PlanItemDialogState();
}

class _PlanItemDialogState extends State<_PlanItemDialog> {
  late final TextEditingController _descricaoController;
  late final TextEditingController _valorController;
  late String _categoria;
  String? _responsavelUserId;
  String? _descricaoError;
  String? _submitError;
  bool _confirmingDelete = false;
  bool _loading = false;

  /// A pessoa tocou numa categoria: o nome digitado não muda mais a escolha.
  bool _categoryTouched = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _descricaoController = TextEditingController(text: item?.descricao ?? widget.initialDescricao ?? '');
    final valor = item?.valorPrevisto ?? widget.initialValor;
    _valorController = TextEditingController(text: valor == null || valor <= 0 ? '' : formatMoneyInput(valor));
    _categoria =
        item?.categoria ??
        widget.initialCategoria ??
        categoryKeyForDescription(widget.initialDescricao ?? '') ??
        planCategories.first.key;
    _categoryTouched = item == null && widget.initialCategoria != null;
    _responsavelUserId = item?.responsavelUserId;
    // Reserva nova: "Hospedagem", "Gasolina", "Bebidas"... já marcam a
    // categoria certa (pedido do autor, 31/10). Editando, a escolha salva vale.
    if (item == null) _descricaoController.addListener(_autoCategory);
  }

  void _autoCategory() {
    if (_categoryTouched) return;
    final key = categoryKeyForDescription(_descricaoController.text);
    if (key != null && key != _categoria) setState(() => _categoria = key);
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final descricao = _descricaoController.text.trim();
    if (descricao.isEmpty) {
      setState(() => _descricaoError = 'Descreva o item.');
      return;
    }
    final valor = parseMoneyInput(_valorController.text);

    setState(() {
      _descricaoError = null;
      _submitError = null;
      _loading = true;
    });

    final input = PlanItemInput(
      descricao: descricao,
      categoria: _categoria,
      valorPrevisto: valor,
      responsavelUserId: _responsavelUserId,
    );
    final error = await widget.onSave(input);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _submitError = error;
        _loading = false;
      });
    }
  }

  Future<void> _delete() async {
    setState(() {
      _submitError = null;
      _loading = true;
    });
    final error = await widget.onDelete!();
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _submitError = error;
        _confirmingDelete = false;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final loading = _loading;
    final members = widget.members;

    return _DialogShell(
      icon: _isEditing ? LucideIcons.pencil : LucideIcons.plus,
      title: _isEditing ? 'Editar reserva' : 'Nova reserva',
      children: [
        AppInput(
          label: 'Descrição',
          controller: _descricaoController,
          hint: 'Ex: Carne, gelo, aluguel do espaço…',
          errorText: _descricaoError,
        ),
        const SizedBox(height: 14),
        const _FieldLabel('Categoria'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in planCategories)
              _Chip(
                label: c.label,
                icon: c.icon,
                active: _categoria == c.key,
                onTap: () => setState(() {
                  _categoria = c.key;
                  _categoryTouched = true;
                }),
              ),
          ],
        ),
        const SizedBox(height: 14),
        AppInput(
          label: _isEditing ? 'Valor previsto' : 'Valor a reservar',
          controller: _valorController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: const [MoneyInputFormatter()],
          prefixText: 'R\$',
          hint: '0,00',
        ),
        const SizedBox(height: 14),
        const _FieldLabel('Responsável'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Chip(
              label: 'Sem responsável',
              active: _responsavelUserId == null,
              onTap: () => setState(() => _responsavelUserId = null),
            ),
            for (var i = 0; i < members.length; i++)
              _MemberChip(
                member: members[i],
                index: i,
                isYou: members[i].userId == widget.currentUserId,
                active: _responsavelUserId == members[i].userId,
                onTap: () => setState(() => _responsavelUserId = members[i].userId),
              ),
          ],
        ),
        if (_submitError != null) ...[
          const SizedBox(height: 12),
          Text(_submitError!, style: AppTypography.listRowSub.on(colors.pagar)),
        ],
        const SizedBox(height: 18),
        if (_isEditing && _confirmingDelete)
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Manter',
                  variant: AppButtonVariant.outline,
                  height: 48,
                  onPressed: loading ? null : () => setState(() => _confirmingDelete = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Excluir',
                  icon: LucideIcons.trash2,
                  variant: AppButtonVariant.dangerSolid,
                  height: 48,
                  loading: loading,
                  onPressed: loading ? null : _delete,
                ),
              ),
            ],
          )
        else
          _DialogActions(loading: loading, onSave: _submit, saveLabel: _isEditing ? 'Salvar' : 'Reservar'),
        if (_isEditing && widget.onDelete != null && !_confirmingDelete) ...[
          const SizedBox(height: 12),
          Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: loading ? null : () => setState(() => _confirmingDelete = true),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.trash2, size: 14, color: colors.pagar),
                    const SizedBox(width: 6),
                    Text(
                      'Excluir reserva',
                      style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(colors.pagar),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MemberChip extends StatelessWidget {
  const _MemberChip({
    required this.member,
    required this.index,
    required this.isYou,
    required this.active,
    required this.onTap,
  });

  final GroupMember member;
  final int index;
  final bool isYou;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Chip(
      label: isYou ? 'Você' : member.nome,
      active: active,
      onTap: onTap,
      leading: MemberAvatar(
        userId: member.userId,
        name: member.nome,
        size: 20,
        radius: 6,
        fontSize: 8,
        backgroundColor: colors.share[index % colors.share.length],
        foregroundColor: Colors.white,
      ),
    );
  }
}
