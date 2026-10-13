import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_input_formatter.dart';

/// Verde fixo (`#4ec294`, o mesmo tom do tema escuro) para o sublinhado e o
/// cursor do campo "valor total" — a faixa `ink` é sempre escura nos dois
/// temas, mesma convenção de `_kSuaParteOnInk` em `GroupHeader` (1b).
const _kAccentOnInk = Color(0xFF4EC294);

/// Faixa `ink` de `AddExpenseScreen` (1c): fechar + título/subtítulo, e o
/// herói "VALOR TOTAL" — um campo editável de verdade (não só exibição),
/// com teclado numérico e o valor sempre tratado como centavos.
class ExpenseHeader extends StatelessWidget {
  const ExpenseHeader({
    super.key,
    required this.groupName,
    required this.payerName,
    required this.totalController,
    required this.onTotalChanged,
    required this.onClose,
  });

  final String groupName;

  /// Nome de quem está lançando (o pagador) — só para as iniciais do avatar
  /// da linha "Pago por você".
  final String payerName;
  final TextEditingController totalController;
  final ValueChanged<String> onTotalChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.of(context).padding.top;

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
                      child: const Icon(LucideIcons.x, size: 18, color: Color(0xFFD9D6CB)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Nova despesa', style: AppTypography.listRowName.on(colors.textOnInk)),
                    const SizedBox(height: 2),
                    Text(
                      'em $groupName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowSub.on(colors.mutedOnInk),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text('VALOR TOTAL', style: AppTypography.heroLabel.on(colors.mutedOnInk)),
          const SizedBox(height: 6),
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _kAccentOnInk, width: 2)),
            ),
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicWidth(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      'R\$ ',
                      style: AppTypography.moneyInputHero
                          .copyWith(fontSize: 22, fontWeight: FontWeight.w600)
                          .on(colors.mutedOnInk),
                    ),
                  ),
                  IntrinsicWidth(
                    // Ao sair do campo, "90" vira "90,00" — confirma que o valor foi
                    // lido em reais (validação pós-piloto, lote C).
                    child: Focus(
                      skipTraversal: true,
                      canRequestFocus: false,
                      onFocusChange: (hasFocus) {
                        if (hasFocus) return;
                        final value = parseMoneyInput(totalController.text);
                        if (value <= 0) return;
                        final formatted = formatMoneyInput(value);
                        if (formatted == totalController.text) return;
                        totalController.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(offset: formatted.length),
                        );
                      },
                      child: TextField(
                        controller: totalController,
                        autofocus: true,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: const [MoneyInputFormatter()],
                        onChanged: onTotalChanged,
                        style: AppTypography.moneyInputHero.on(colors.textOnInk),
                        cursorColor: _kAccentOnInk,
                        textAlign: TextAlign.left,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          hintText: '0,00',
                          hintStyle: AppTypography.moneyInputHero.on(colors.mutedOnInk),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // M2 do piloto: o backend sempre grava o usuário logado como
          // pagador (`POST /api/expenses` não aceita outro), mas o formulário
          // não dizia isso. Só informativo — não é um seletor.
          Row(
            children: [
              MemberAvatar(
                name: payerName,
                size: 24,
                radius: 8,
                fontSize: 9.5,
                backgroundColor: colors.receberSolid,
                foregroundColor: Colors.white,
              ),
              const SizedBox(width: 8),
              Text('Pago por ', style: AppTypography.listRowSub.on(colors.mutedOnInk)),
              Text('você', style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(colors.textOnInk)),
            ],
          ),
        ],
      ),
    );
  }
}
