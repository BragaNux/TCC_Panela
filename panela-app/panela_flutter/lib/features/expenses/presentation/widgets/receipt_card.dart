import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../data/receipt_models.dart';
import '../viewmodels/add_expense_viewmodel.dart';

/// Cartão do "Ler cupom" no topo do formulário da Nova despesa (1c). Três
/// estados (o `idle` não monta nada):
/// - **lendo**: miniatura + "Lendo o cupom…" + linhas-fantasma + "Cancelar";
/// - **pronto**: "Lido do cupom", data, nº de itens, confiança, aviso de
///   conferência quando a confiança não é alta e os itens recolhíveis;
/// - **erro**: mensagem amigável + "Tentar outra foto".
///
/// Visual de bloco de IA do app (borda tracejada, ícone em `iaBg`/`ia`),
/// como "Entender as contas com IA". Nada de verde: é informação, não ação
/// primária nem dinheiro a receber.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({
    super.key,
    required this.status,
    required this.photo,
    required this.reading,
    required this.error,
    required this.dateUsed,
    required this.onCancel,
    required this.onDismiss,
    required this.onRetry,
    required this.onPhotoTap,
  });

  final ReceiptScanStatus status;
  final Uint8List? photo;
  final ReceiptReading? reading;
  final String? error;

  /// A data do cupom vai no payload (falso quando não foi lida ou está no
  /// futuro).
  final bool dateUsed;
  final VoidCallback onCancel;
  final VoidCallback onDismiss;
  final VoidCallback onRetry;
  final VoidCallback onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.durationOf(context, AppMotion.medium);
    final Widget child = switch (status) {
      ReceiptScanStatus.idle => const SizedBox(width: double.infinity),
      ReceiptScanStatus.reading => _Reading(key: const ValueKey('reading'), photo: photo, onCancel: onCancel),
      ReceiptScanStatus.done => _Done(
          key: const ValueKey('done'),
          photo: photo,
          reading: reading!,
          dateUsed: dateUsed,
          onDismiss: onDismiss,
          onPhotoTap: onPhotoTap,
        ),
      ReceiptScanStatus.error => _Error(
          key: const ValueKey('error'),
          photo: photo,
          message: error ?? AddExpenseViewModel.receiptRetryMessage,
          onRetry: onRetry,
          onDismiss: onDismiss,
        ),
    };

    return AnimatedSize(
      duration: duration,
      curve: AppMotion.standard,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppMotion.standard,
        switchOutCurve: AppMotion.exit,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        child: status == ReceiptScanStatus.idle
            ? child
            : Padding(
                key: child.key,
                padding: const EdgeInsets.only(bottom: 14),
                child: child,
              ),
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Sem preenchimento: o traço do `DashedBorder` é pintado por baixo do
    // filho (mesmo desenho de "Entender as contas com IA").
    return DashedBorder(
      color: colors.lineStrong,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        child: child,
      ),
    );
  }
}

/// Miniatura 56×56 da foto (ou o ícone, se não houver bytes).
class _Thumb extends StatelessWidget {
  const _Thumb({required this.photo, this.onTap});

  final Uint8List? photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(12);
    final Widget image = photo == null
        ? Container(
            color: colors.iaBg,
            alignment: Alignment.center,
            child: Icon(LucideIcons.receiptText, size: 22, color: colors.ia),
          )
        : Image.memory(photo!, fit: BoxFit.cover, gaplessPlayback: true, cacheWidth: 168);
    final thumb = ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: 56,
        height: 56,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: colors.line)),
          child: image,
        ),
      ),
    );
    if (onTap == null || photo == null) return thumb;
    return Semantics(
      button: true,
      label: 'Ver a foto do cupom',
      child: Tooltip(
        message: 'Ver a foto',
        child: GestureDetector(onTap: onTap, child: thumb),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap, required this.tooltip});

  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(LucideIcons.x, size: 17, color: colors.textMuted),
          ),
        ),
      ),
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading({super.key, required this.photo, required this.onCancel});

  final Uint8List? photo;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(photo: photo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.sparkles, size: 14, color: colors.ia),
                        const SizedBox(width: 6),
                        Text(
                          'Lendo o cupom…',
                          style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600).on(colors.text),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'A IA está conferindo valor, data e itens. Leva alguns segundos.',
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                    const SizedBox(height: 10),
                    const Skeleton(
                      label: 'Lendo o cupom',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(widthFactor: 0.7, child: SkeletonBox(height: 10)),
                          SizedBox(height: 7),
                          FractionallySizedBox(widthFactor: 0.45, child: SkeletonBox(height: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Cancelar',
            variant: AppButtonVariant.outline,
            height: 44,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({super.key, required this.photo, required this.message, required this.onRetry, required this.onDismiss});

  final Uint8List? photo;
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(photo: photo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.circleAlert, size: 14, color: colors.pagar),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Não deu pra ler o cupom',
                            style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600).on(colors.text),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(message, style: AppTypography.listRowSub.copyWith(fontSize: 12).on(colors.textBody)),
                  ],
                ),
              ),
              _CloseButton(onTap: onDismiss, tooltip: 'Fechar'),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Tentar outra foto',
            icon: LucideIcons.camera,
            variant: AppButtonVariant.outline,
            height: 44,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _Done extends StatefulWidget {
  const _Done({
    super.key,
    required this.photo,
    required this.reading,
    required this.dateUsed,
    required this.onDismiss,
    required this.onPhotoTap,
  });

  final Uint8List? photo;
  final ReceiptReading reading;
  final bool dateUsed;
  final VoidCallback onDismiss;
  final VoidCallback onPhotoTap;

  @override
  State<_Done> createState() => _DoneState();
}

class _DoneState extends State<_Done> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final r = widget.reading;
    final n = r.itens.length;
    final meta = [
      if (r.data != null) 'Compra em ${formatReceiptDate(r.data!)}',
      if (n > 0) n == 1 ? '1 item' : '$n itens',
    ].join(' · ');

    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(photo: widget.photo, onTap: widget.onPhotoTap),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.sparkles, size: 14, color: colors.ia),
                        const SizedBox(width: 6),
                        Text(
                          'Lido do cupom',
                          style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600).on(colors.text),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (r.descricao.isNotEmpty)
                      Text(
                        r.descricao,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.listRowSub.copyWith(fontSize: 12).on(colors.textBody),
                      ),
                    if (meta.isNotEmpty) Text(meta, style: AppTypography.listRowSub.on(colors.textMuted)),
                    Text(
                      'Confiança ${confidenceLabel(r.confianca)}',
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                  ],
                ),
              ),
              _CloseButton(onTap: widget.onDismiss, tooltip: 'Remover leitura do cupom'),
            ],
          ),
          if (r.needsReview) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: colors.pagarBg, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Icon(LucideIcons.triangleAlert, size: 14, color: colors.pagar),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Confira os valores antes de salvar.',
                      style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(colors.pagar),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (r.data != null && !widget.dateUsed) ...[
            const SizedBox(height: 8),
            Text(
              'A data lida está no futuro e não foi usada. A despesa fica com a data de hoje.',
              style: AppTypography.listRowSub.on(colors.textMuted),
            ),
          ],
          if (n > 0) ...[
            const SizedBox(height: 6),
            Semantics(
              button: true,
              expanded: _expanded,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _expanded = !_expanded),
                child: SizedBox(
                  height: AppSpacing.minTouchTarget,
                  child: Row(
                    children: [
                      Text(
                        _expanded ? 'Esconder itens' : (n == 1 ? 'Ver o item' : 'Ver os $n itens'),
                        style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600).on(colors.textBody),
                      ),
                      const SizedBox(width: 4),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: AppMotion.durationOf(context, AppMotion.fast),
                        curve: AppMotion.standard,
                        child: Icon(LucideIcons.chevronDown, size: 16, color: colors.textBody),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: AppMotion.durationOf(context, AppMotion.medium),
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: _expanded ? _ItemList(reading: r) : const SizedBox(width: double.infinity),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemList extends StatelessWidget {
  const _ItemList({required this.reading});

  final ReceiptReading reading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final itemStyle = AppTypography.listRowSub.copyWith(fontSize: 12.5).on(colors.textBody);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(AppRadius.input)),
      child: Column(
        children: [
          for (final item in reading.itens)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(item.descricao, style: itemStyle)),
                  const SizedBox(width: 10),
                  Text(MoneyText.format(item.valor), style: AppTypography.moneyList.copyWith(fontSize: 12.5).on(colors.textBody)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Divider(height: 1, color: colors.line),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total pago',
                    style: AppTypography.listRowSub.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600).on(colors.text),
                  ),
                ),
                Text(MoneyText.format(reading.valor), style: AppTypography.moneyList.on(colors.text)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String confidenceLabel(ReceiptConfidence c) => switch (c) {
      ReceiptConfidence.alta => 'alta',
      ReceiptConfidence.media => 'média',
      ReceiptConfidence.baixa => 'baixa',
    };

/// "12/10/2026".
String formatReceiptDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
