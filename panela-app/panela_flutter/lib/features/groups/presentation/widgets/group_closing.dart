import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/money_text.dart';
import '../viewmodels/group_detail_viewmodel.dart';

/// Fechamento da panela (no app antigo era o "Finalizar" + a tela "Rateio
/// Finalizado"; na migração pro Flutter tinha ficado de fora).
///
/// - Panela aberta: [GroupCloseSection], no fim do Resumo, com o relatório
///   parcial pra qualquer membro e "Encerrar panela" só pra quem criou.
/// - Panela encerrada: [GroupClosedCard], no topo do Resumo, com total, sua
///   parte, seu saldo e o relatório final pra ver ou compartilhar.

/// Cartão do topo do Resumo quando a panela foi encerrada.
class GroupClosedCard extends StatelessWidget {
  const GroupClosedCard({super.key, required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final when = viewModel.group?.finalizadoEm;
    final saldo = viewModel.saldoUsuario;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                child: Icon(LucideIcons.flagTriangleRight, size: 18, color: colors.text),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Panela encerrada', style: AppTypography.listRowName.copyWith(fontSize: 15).on(colors.text)),
                    const SizedBox(height: 2),
                    Text(
                      when == null
                          ? 'Ninguém lança nem apaga despesas.'
                          : 'Em ${_date(when)}. Ninguém lança nem apaga despesas.',
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _Stat(label: 'Gasto total', child: MoneyText(viewModel.gastoTotal, size: 15, tone: MoneyTone.neutral))),
              Expanded(child: _Stat(label: 'Sua parte', child: MoneyText(viewModel.suaParte, size: 15, tone: MoneyTone.neutral))),
              Expanded(
                child: _Stat(
                  label: saldo > 0.005
                      ? 'Você recebe'
                      : saldo < -0.005
                          ? 'Você paga'
                          : 'Seu saldo',
                  child: saldo.abs() < 0.005
                      ? Text('quite', style: AppTypography.listRowName.copyWith(fontSize: 15).on(colors.textMuted))
                      : MoneyText(saldo.abs(), size: 15, tone: saldo > 0 ? MoneyTone.receber : MoneyTone.pagar),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ReportButtons(viewModel: viewModel, primaryLabel: 'Compartilhar relatório'),
        ],
      ),
    );
  }

  static String _date(DateTime d) {
    final l = d.toLocal();
    return '${l.day.toString().padLeft(2, '0')}/${l.month.toString().padLeft(2, '0')}/${l.year}';
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.listRowSub.copyWith(fontSize: 11.5).on(colors.textMuted)),
        const SizedBox(height: 3),
        child,
      ],
    );
  }
}

/// Fim do Resumo com a panela aberta: relatório parcial e, pra quem criou,
/// "Encerrar panela".
class GroupCloseSection extends StatelessWidget {
  const GroupCloseSection({super.key, required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final creator = viewModel.isCreator;
    final canClose = viewModel.hasRealExpenses;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Fechar a panela', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text)),
          const SizedBox(height: 4),
          Text(
            creator
                ? 'Quando todo mundo tiver lançado o que gastou, encerre a panela: cada um recebe o resumo '
                    'final. Até lá, o relatório sai parcial.'
                : 'Quando a panela acabar, ${viewModel.creatorName} encerra e cada um recebe o resumo final. '
                    'Até lá, o relatório sai parcial.',
            style: AppTypography.body.copyWith(fontSize: 12.5, color: colors.textMuted),
          ),
          const SizedBox(height: 14),
          _ReportButtons(viewModel: viewModel, primaryLabel: null),
          if (creator) ...[
            const SizedBox(height: 10),
            AppButton(
              label: 'Encerrar panela',
              icon: LucideIcons.flagTriangleRight,
              variant: AppButtonVariant.dark,
              height: AppSpacing.minTouchTarget + 4,
              loading: viewModel.finalizing,
              onPressed: !canClose || viewModel.finalizing ? null : () => _close(context),
            ),
            if (!canClose) ...[
              const SizedBox(height: 6),
              Text(
                'Lance ao menos uma despesa antes de encerrar.',
                textAlign: TextAlign.center,
                style: AppTypography.listRowSub.on(colors.textMuted),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _close(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmFinalizeGroup(context, pendingTransfers: viewModel.transactions.length);
    if (!ok) return;
    final error = await viewModel.finalize();
    if (error == null) {
      AppSnackBar.showOn(messenger, 'Panela encerrada. Todos receberam o resumo final.', tone: SnackTone.success);
    } else {
      AppSnackBar.showOn(messenger, error, tone: SnackTone.error);
    }
  }
}

/// "Ver relatório" e "Compartilhar": com [primaryLabel] (panela encerrada)
/// compartilhar é a ação principal; sem (aberta), os dois são secundários e
/// o PDF é o parcial.
class _ReportButtons extends StatefulWidget {
  const _ReportButtons({required this.viewModel, required this.primaryLabel});

  final GroupDetailViewModel viewModel;
  final String? primaryLabel;

  @override
  State<_ReportButtons> createState() => _ReportButtonsState();
}

class _ReportButtonsState extends State<_ReportButtons> {
  /// Qual botão está trabalhando (o outro fica desabilitado, sem spinner).
  bool? _sharing;

  Future<void> _run({required bool share}) async {
    if (_sharing != null) return;
    setState(() => _sharing = share);
    await runReportAction(context, widget.viewModel, share: share);
    if (mounted) setState(() => _sharing = null);
  }

  @override
  Widget build(BuildContext context) {
    final busy = _sharing != null;
    final view = AppButton(
      label: 'Ver relatório',
      icon: LucideIcons.fileText,
      variant: AppButtonVariant.outline,
      height: AppSpacing.minTouchTarget + 4,
      loading: _sharing == false,
      onPressed: busy ? null : () => _run(share: false),
    );
    final share = AppButton(
      label: widget.primaryLabel ?? 'Compartilhar',
      icon: LucideIcons.share2,
      variant: widget.primaryLabel == null ? AppButtonVariant.outline : AppButtonVariant.primary,
      height: AppSpacing.minTouchTarget + 4,
      loading: _sharing == true,
      onPressed: busy ? null : () => _run(share: true),
    );
    if (widget.primaryLabel != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [share, const SizedBox(height: 8), view],
      );
    }
    return Row(
      children: [
        Expanded(child: view),
        const SizedBox(width: 10),
        Expanded(child: share),
      ],
    );
  }
}

/// Baixa o PDF, guarda num arquivo temporário e abre (visualizador de PDF
/// do celular) ou compartilha (WhatsApp, e-mail, Drive...).
Future<void> runReportAction(BuildContext context, GroupDetailViewModel viewModel, {required bool share}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final bytes = await viewModel.downloadReport();
    final dir = await getTemporaryDirectory();
    final name = _fileName(viewModel.group?.nome ?? 'panela', final_: viewModel.isFinalized);
    final file = await File('${dir.path}/$name').writeAsBytes(bytes, flush: true);
    AppHaptics.success();
    if (share) {
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Relatório da panela ${viewModel.group?.nome ?? ''}'.trim(),
        text: viewModel.isFinalized
            ? 'Relatório final da panela ${viewModel.group?.nome ?? ''}, feito no Panela.'
            : 'Relatório parcial da panela ${viewModel.group?.nome ?? ''}, feito no Panela.',
      ));
    } else {
      final result = await OpenFilex.open(file.path, type: 'application/pdf');
      if (result.type == ResultType.noAppToOpen) {
        AppSnackBar.showOn(messenger, 'Nenhum app para abrir PDF neste celular. Use "Compartilhar".');
      } else if (result.type != ResultType.done) {
        AppSnackBar.showOn(messenger, 'Não deu pra abrir o PDF. Tente "Compartilhar".', tone: SnackTone.error);
      }
    }
  } on ApiException catch (e) {
    AppSnackBar.showOn(messenger, e.message, tone: SnackTone.error);
  } catch (_) {
    AppSnackBar.showOn(messenger, 'Não foi possível gerar o relatório. Tente de novo.', tone: SnackTone.error);
  }
}

/// "relatorio-aniversario-da-bruna.pdf" (sem acento nem espaço: alguns apps
/// de destino estranham).
String _fileName(String groupName, {required bool final_}) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const to = 'aaaaaeeeeiiiiooooouuuuc';
  final b = StringBuffer();
  for (final ch in groupName.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  var slug = b.toString().replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  if (slug.isEmpty) slug = 'panela';
  if (slug.length > 40) slug = slug.substring(0, 40);
  return final_ ? 'relatorio-$slug.pdf' : 'relatorio-parcial-$slug.pdf';
}

/// "Encerrar a panela?": diz o que muda antes de confirmar. Devolve `true`
/// só se a pessoa confirmou.
Future<bool> confirmFinalizeGroup(BuildContext context, {required int pendingTransfers}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      Widget point(IconData icon, String text) => Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 15, color: colors.textBody),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(text, style: AppTypography.body.copyWith(fontSize: 13.5).on(colors.textBody))),
              ],
            ),
          );
      return Dialog(
        backgroundColor: colors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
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
                    decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(11)),
                    child: Icon(LucideIcons.flagTriangleRight, size: 17, color: colors.text),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Encerrar a panela?', style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              point(LucideIcons.lock, 'Ninguém mais lança nem apaga despesas.'),
              point(LucideIcons.bell, 'Cada pessoa recebe o resumo final: o total, a parte dela e o saldo.'),
              point(LucideIcons.fileText, 'O relatório final fica pronto pra ver e compartilhar.'),
              if (pendingTransfers > 0)
                point(
                  LucideIcons.arrowLeftRight,
                  pendingTransfers == 1
                      ? 'O acerto continua valendo: ainda falta 1 transferência.'
                      : 'O acerto continua valendo: ainda faltam $pendingTransfers transferências.',
                ),
              const SizedBox(height: 18),
              AppButton(
                label: 'Encerrar panela',
                variant: AppButtonVariant.dark,
                height: 48,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Agora não',
                variant: AppButtonVariant.outline,
                height: 48,
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
