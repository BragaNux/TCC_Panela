import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/receipt_models.dart';

/// "Ler cupom" (1c): de onde vem a foto. Devolve `null` se a pessoa fechar.
///
/// A linha de LGPD é verdade: o backend lê a imagem em memória e não grava
/// (`AiController.ReadReceipt`).
Future<ImageSource?> showReceiptSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
    ),
    builder: (sheetContext) {
      final colors = sheetContext.colors;
      return SafeArea(
        top: false,
        child: Padding(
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
              Text('Ler cupom', style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text)),
              const SizedBox(height: 4),
              Text(
                'Fotografe o cupom ou a nota fiscal. A IA preenche valor, descrição e categoria, '
                'e você confere antes de salvar.',
                style: AppTypography.body.copyWith(fontSize: 13).on(colors.textMuted),
              ),
              const SizedBox(height: 14),
              _SourceOption(
                icon: LucideIcons.camera,
                label: 'Tirar foto',
                sub: 'Com boa luz e o total aparecendo',
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
              const SizedBox(height: 8),
              _SourceOption(
                icon: LucideIcons.image,
                label: 'Escolher da galeria',
                sub: 'Uma foto que você já tirou',
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(LucideIcons.shieldCheck, size: 14, color: colors.textMuted),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'A foto é enviada para a IA só para ler o cupom e não fica guardada.',
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SourceOption extends StatelessWidget {
  const _SourceOption({required this.icon, required this.label, required this.sub, required this.onTap});

  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.input);
    return Material(
      // Preenchido, sem contorno (autor, 02/11).
      color: colors.surfaceAlt,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 19, color: colors.textBody),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTypography.listRowName.on(colors.text)),
                    Text(sub, style: AppTypography.listRowSub.on(colors.textMuted)),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 18, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A pessoa já tinha digitado valor ou descrição: pergunta antes de trocar
/// pelo que veio do cupom. `true` = usar o cupom; `false` = manter o que
/// digitou (o cupom só preenche o que estiver vazio).
Future<bool> confirmReceiptOverwrite(BuildContext context, ReceiptReading reading) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      final summary = [
        if (reading.valor > 0) MoneyText.format(reading.valor),
        if (reading.descricao.isNotEmpty) reading.descricao,
      ].join(' · ');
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
                    decoration: BoxDecoration(color: colors.iaBg, borderRadius: BorderRadius.circular(11)),
                    child: Icon(LucideIcons.receiptText, size: 17, color: colors.ia),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Usar os dados do cupom?',
                      style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Você já preencheu valor ou descrição. O cupom diz: $summary.',
                style: AppTypography.body.copyWith(fontSize: 13.5).on(colors.textBody),
              ),
              const SizedBox(height: 18),
              AppButton(
                label: 'Usar dados do cupom',
                variant: AppButtonVariant.dark,
                height: 48,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Manter o que digitei',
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

/// Foto do cupom em tela cheia, com zoom, para conferir os valores.
Future<void> showReceiptPhoto(BuildContext context, Uint8List bytes) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Stack(
        children: [
          InteractiveViewer(
            maxScale: 5,
            child: Center(child: Image.memory(bytes, fit: BoxFit.contain, gaplessPlayback: true)),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Tooltip(
              message: 'Fechar',
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(dialogContext).pop(),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(LucideIcons.x, size: 20, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Segunda redução quando a foto ainda passa do limite depois do
/// `image_picker` (`maxWidth 1600`, `imageQuality 80`; a qualidade não vale
/// para PNG). O `dart:ui` só codifica PNG, então reduz a largura até caber;
/// devolve os bytes originais se nada adiantar (o viewmodel avisa).
Future<Uint8List> shrinkReceiptImage(Uint8List bytes, {required int maxBytes}) async {
  if (bytes.length <= maxBytes) return bytes;
  for (final width in const [1200, 900, 700]) {
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: width);
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      frame.image.dispose();
      codec.dispose();
      if (data == null) continue;
      final out = data.buffer.asUint8List();
      if (out.length <= maxBytes) return out;
    } catch (_) {
      return bytes;
    }
  }
  return bytes;
}
