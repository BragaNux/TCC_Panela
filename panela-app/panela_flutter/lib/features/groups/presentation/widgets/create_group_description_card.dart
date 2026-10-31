import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/tap_to_edit.dart';

/// Cartão "Descrição" de `CreateGroupScreen` (1h): título + badge
/// "opcional", texto de ajuda e a textarea (radius 13, `minHeight 76`).
class CreateGroupDescriptionCard extends StatelessWidget {
  const CreateGroupDescriptionCard({super.key, required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyle = AppTypography.input.copyWith(fontSize: 14, height: 1.5);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text('Descrição', style: AppTypography.listRowName.copyWith(fontSize: 13).on(colors.text)),
              ),
              Text('Opcional', style: AppTypography.listRowTrailingLegend.on(colors.textMuted)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Objetivo, prazo, local, quantas pessoas: a IA usa isso para sugerir quantidades e custos.',
            style: AppTypography.listRowSub.copyWith(height: 1.5).on(colors.textMuted),
          ),
          const SizedBox(height: 10),
          TapToEdit(
            child: Container(
              constraints: const BoxConstraints(minHeight: 76),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: colors.lineStrong),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                minLines: 2,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: textStyle.on(colors.text),
                cursorColor: colors.receber,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  hintText: 'Ex.: sábado no sítio do Léo, 6 pessoas, cada um leva bebida',
                  hintStyle: textStyle.on(colors.textMuted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
