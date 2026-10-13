import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Verde fixo (`#4ec294`, o mesmo tom do tema escuro) do sublinhado e do
/// cursor do nome editável — a faixa `ink` é sempre escura nos dois temas,
/// mesma convenção de `_kAccentOnInk` em `ExpenseHeader` (1c).
const _kAccentOnInk = Color(0xFF4EC294);

/// Faixa `ink` de `CreateGroupScreen` (1h): fechar + "Nova panela", rótulo
/// "NOME" e o nome da panela como **título editável** 26/700 sobre a borda
/// inferior de 2px — mesmo padrão do herói "VALOR TOTAL" de `ExpenseHeader`.
///
/// Diferença de layout em relação à 1c: lá o sublinhado abraça o número
/// (`IntrinsicWidth` dentro de uma `Row`); aqui o `.dc.html` desenha o
/// sublinhado na largura toda, então o `TextField` fica direto na `Column`
/// (largura já limitada, sem o problema de `InputDecorator` com largura
/// infinita descrito em `PROGRESS.md`).
class CreateGroupHeader extends StatelessWidget {
  const CreateGroupHeader({
    super.key,
    required this.nameController,
    required this.onNameChanged,
    required this.onClose,
  });

  final TextEditingController nameController;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.of(context).padding.top;
    final titleStyle = AppTypography.screenTitleLarge.copyWith(fontSize: 26);

    return Container(
      width: double.infinity,
      decoration: colors.inkHeader,
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, topInset + 12, AppSpacing.lg, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Tooltip(
                message: 'Fechar',
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Material(
                    color: colors.inkAlt,
                    borderRadius: BorderRadius.circular(AppRadius.chip + 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.chip + 2),
                      onTap: onClose,
                      child: const Icon(LucideIcons.x, size: 19, color: Color(0xFFD9D6CB)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Nova panela', style: AppTypography.listRowName.on(colors.textOnInk)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('NOME', style: AppTypography.heroLabel.on(colors.mutedOnInk)),
          const SizedBox(height: 8),
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _kAccentOnInk, width: 2)),
            ),
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              controller: nameController,
              autofocus: true,
              minLines: 1,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: onNameChanged,
              style: titleStyle.on(colors.textOnInk),
              cursorColor: _kAccentOnInk,
              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                // Pós-piloto (baixa): o exemplo em `mutedOnInk` cheio, grande,
                // parecia texto já preenchido — "Ex.:" + opacidade menor.
                hintText: 'Ex.: Churrasco do fim de semana',
                hintStyle: titleStyle.on(colors.mutedOnInk.withValues(alpha: 0.55)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
