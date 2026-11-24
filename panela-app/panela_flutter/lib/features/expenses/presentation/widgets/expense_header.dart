import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/ink_icon_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_input_formatter.dart';
import '../../../../core/widgets/tap_to_edit.dart';
import '../../../onboarding/guide/guide.dart';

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
    this.payerId,
    required this.totalController,
    required this.onTotalChanged,
    required this.onClose,
    this.onScanReceipt,
    this.title = 'Nova despesa',
    this.payerIsYou = true,
    this.autofocusTotal = true,
    this.showScanReceipt = true,
  });

  /// "Nova despesa" ou "Editar despesa".
  final String title;

  /// Na edição a despesa pode ser de outra pessoa: "Pago por Bruna Lima".
  final bool payerIsYou;

  /// Na edição o valor já vem preenchido: não abre o teclado sozinho.
  final bool autofocusTotal;

  /// "Ler cupom" só na Nova despesa (na edição os campos já vêm da despesa).
  final bool showScanReceipt;

  /// "Ler cupom" (foto do cupom preenche a despesa com IA). `null` deixa o
  /// botão desabilitado (ex.: enquanto uma leitura está em andamento).
  final VoidCallback? onScanReceipt;

  final String groupName;

  /// Nome de quem pagou: iniciais do avatar e, se não for você, o nome na
  /// linha "Pago por".
  final String payerName;

  /// Pra mostrar a foto de quem paga.
  final String? payerId;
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
              InkIconButton(icon: LucideIcons.x, tooltip: 'Fechar', onPressed: onClose),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTypography.listRowName.on(colors.textOnInk)),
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
          // Bloco do valor centralizado e com o sublinhado na largura toda: o
          // valor colado à esquerda, com o traço só do tamanho do número,
          // parecia "preso no canto" (feedback do autor).
          Center(child: Text('VALOR TOTAL', style: AppTypography.heroLabel.on(colors.mutedOnInk))),
          const SizedBox(height: 10),
          GuideTarget(
            id: 'expense.total',
            child: TapToEdit(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: _kAccentOnInk, width: 2)),
                ),
                padding: const EdgeInsets.only(bottom: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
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
                            autofocus: autofocusTotal,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: const [MoneyInputFormatter()],
                            onChanged: onTotalChanged,
                            style: AppTypography.moneyInputHero.on(colors.textOnInk),
                            cursorColor: _kAccentOnInk,
                            textAlign: TextAlign.center,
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
            ),
          ),
          const SizedBox(height: 14),
          // M2 do piloto: o backend sempre grava o usuário logado como
          // pagador (`POST /api/expenses` não aceita outro), mas o formulário
          // não dizia isso. Só informativo — não é um seletor.
          Row(
            children: [
              MemberAvatar(
                userId: payerId,
                name: payerName,
                size: 24,
                radius: 8,
                fontSize: 9.5,
                backgroundColor: colors.receberSolid,
                foregroundColor: Colors.white,
              ),
              const SizedBox(width: 8),
              // Encolhe (reticências) antes de empurrar o "Ler cupom" pra
              // fora em tela estreita / fonte grande.
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'Pago por ', style: AppTypography.listRowSub.on(colors.mutedOnInk)),
                      TextSpan(
                        text: payerIsYou ? 'você' : payerName,
                        style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(colors.textOnInk),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showScanReceipt) ...[
                const SizedBox(width: 8),
                GuideTarget(id: 'expense.receipt', child: _ScanReceiptButton(onTap: onScanReceipt)),
              ] else
                // Mesma altura do botão, para a faixa não encolher na edição.
                const SizedBox(height: 40),
            ],
          ),
        ],
      ),
    );
  }
}

/// Botão secundário "Ler cupom" sobre a faixa `ink`: mesmo preenchimento
/// `inkAlt` do "fechar", com borda clara pra ler como ação (não como
/// rótulo). Nada de verde: é atalho de preenchimento, não a ação primária
/// (que continua sendo "Salvar despesa").
class _ScanReceiptButton extends StatelessWidget {
  const _ScanReceiptButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.chip + 2);
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Ler cupom: preencher a despesa com a foto do cupom',
      excludeSemantics: true,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.5,
        duration: AppMotion.durationOf(context, AppMotion.fast),
        child: Material(
          // Preenchido, sem contorno (autor, 02/11): um tom mais claro que o
          // `inkAlt` pra se destacar da faixa escura.
          color: colors.textOnInk.withValues(alpha: 0.14),
          shape: RoundedRectangleBorder(borderRadius: radius),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.scanText, size: 16, color: kIconOnInk),
                  const SizedBox(width: 7),
                  Text(
                    'Ler cupom',
                    style: AppTypography.metaSmall.copyWith(fontWeight: FontWeight.w600).on(colors.textOnInk),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
