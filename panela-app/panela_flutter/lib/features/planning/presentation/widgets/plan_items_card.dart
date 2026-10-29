import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/plan_models.dart';
import '../viewmodels/plan_viewmodel.dart';
import 'plan_format.dart';
import 'plan_progress_bar.dart';

/// Card "Envelopes" da `PlanScreen`: uma linha por item planejado (ícone de
/// categoria, descrição, responsável, previsto/realizado + barra), a linha
/// "R$ X ainda não reservado" quando há teto sobrando, e o botão "Reservar
/// valor" (era "Adicionar item" — M7 do piloto: o verbo da tarefa, "reservar",
/// não aparecia em lugar nenhum). Tocar uma linha abre editar/excluir; com a panela
/// finalizada (`onAddItem`/`onEditItem` nulos) tudo fica só leitura.
class PlanItemsCard extends StatelessWidget {
  const PlanItemsCard({
    super.key,
    required this.viewModel,
    required this.onAddItem,
    required this.onEditItem,
    this.showProgress = true,
  });

  /// No passo a passo ainda é planejamento: "realizado R$ 0,00" e a barra
  /// vazia em cada reserva só fazem barulho.
  final bool showProgress;

  final PlanViewModel viewModel;
  final VoidCallback? onAddItem;
  final ValueChanged<PlanItem>? onEditItem;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final items = viewModel.items;
    final unreserved = viewModel.unreservedAmount;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Reservas', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text)),
              const Spacer(),
              if (items.isNotEmpty) ...[
                Text(
                  items.length == 1 ? '1 item · ' : '${items.length} itens · ',
                  style: AppTypography.listRowTrailingLegend.on(colors.textMuted),
                ),
                MoneyText(viewModel.progress.somaItens, size: 11, tone: MoneyTone.neutral,
                    style: TextStyle(color: colors.textMuted, fontWeight: FontWeight.w600)),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Reserve uma parte do orçamento para cada tipo de gasto.',
            style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
          ),
          if (unreserved != null) ...[
            const SizedBox(height: 10),
            _UnreservedLine(amount: unreserved),
          ],
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Nenhuma reserva ainda. Reserve um valor à mão ou peça sugestões '
                'pra IA no bloco logo abaixo.',
                style: AppTypography.body.copyWith(fontSize: 12.5, color: colors.textMuted),
              ),
            )
          else ...[
            const SizedBox(height: 4),
            for (final item in items)
              _PlanItemRow(
                item: item,
                responsavel: viewModel.responsavelLabel(item),
                showProgress: showProgress,
                onTap: onEditItem == null ? null : () => onEditItem!(item),
              ),
          ],
          if (onAddItem != null) ...[
          const SizedBox(height: 14),
          AppButton(
            label: 'Reservar valor',
            icon: LucideIcons.plus,
            variant: AppButtonVariant.outline,
            height: 44,
            onPressed: onAddItem,
          ),
          ],
        ],
      ),
    );
  }
}

/// "R$ X ainda não reservado em envelopes" — só com teto definido e
/// envelopes somando menos que ele (M7 do piloto). Neutro: não é dinheiro a
/// receber nem a pagar, é orçamento livre.
class _UnreservedLine extends StatelessWidget {
  const _UnreservedLine({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(LucideIcons.walletMinimal, size: 15, color: colors.textBody),
          const SizedBox(width: 8),
          MoneyText(amount, size: 13, tone: MoneyTone.neutral, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              'do orçamento ainda sem reserva',
              maxLines: 2,
              style: AppTypography.body.copyWith(fontSize: 12.5, height: 1.25, color: colors.textBody),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanItemRow extends StatelessWidget {
  const _PlanItemRow({required this.item, required this.responsavel, required this.onTap, required this.showProgress});

  final PlanItem item;
  final bool showProgress;
  final String? responsavel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final category = planCategoryFor(item.categoria);
    final over = item.estourou;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.divider))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                child: Icon(category.icon, size: 18, color: colors.textBody),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowName.copyWith(fontSize: 14, height: 1.35).on(colors.text),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      responsavel == null ? 'sem responsável' : 'responsável: $responsavel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(fontSize: 12, height: 1.2, color: colors.textMuted),
                    ),
                    if (showProgress) ...[
                      const SizedBox(height: 7),
                      PlanProgressBar(fraction: item.fraction, over: over),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MoneyText(item.valorPrevisto, size: 14.5, tone: MoneyTone.neutral),
                  if (showProgress) ...[
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('realizado ', style: AppTypography.body.copyWith(fontSize: 11.5, height: 1.2, color: colors.textMuted)),
                      MoneyText(
                        item.valorRealizado,
                        size: 11.5,
                        // Gasto dentro do previsto é neutro (M4 do piloto).
                        tone: over ? MoneyTone.pagar : MoneyTone.neutral,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
