import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';

/// Lado da foto que vai pro servidor (o maior avatar do app tem 72 px; 512
/// sobra pra tela de alta densidade).
const _outputSize = 512.0;

/// Editor da foto de perfil: arrasta pra enquadrar, pinça pra dar zoom, e o
/// recorte é o quadrado arredondado em que a foto aparece no app. Devolve o
/// PNG 512x512 do recorte, ou `null` se a pessoa cancelou.
Future<Uint8List?> showPhotoCropper(BuildContext context, Uint8List bytes) async {
  final image = await decodeImageFromList(bytes);
  if (!context.mounted) return null;
  return Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => _PhotoCropper(bytes: bytes, image: image)),
  );
}

class _PhotoCropper extends StatefulWidget {
  const _PhotoCropper({required this.bytes, required this.image});

  final Uint8List bytes;
  final ui.Image image;

  @override
  State<_PhotoCropper> createState() => _PhotoCropperState();
}

class _PhotoCropperState extends State<_PhotoCropper> {
  final _boundaryKey = GlobalKey();
  final _controller = TransformationController();
  double? _centeredFor;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Tamanho da foto pra cobrir o quadro todo (o lado menor = o quadro).
  Size _coverSize(double frame) {
    final w = widget.image.width.toDouble();
    final h = widget.image.height.toDouble();
    final scale = frame / math.min(w, h);
    return Size(w * scale, h * scale);
  }

  /// Começa centralizado (só na primeira vez de cada tamanho de quadro).
  void _centerOnce(double frame) {
    if (_centeredFor == frame) return;
    _centeredFor = frame;
    final cover = _coverSize(frame);
    _controller.value = Matrix4.identity()
      ..translateByDouble(-(cover.width - frame) / 2, -(cover.height - frame) / 2, 0, 1);
  }

  Future<void> _confirm(double frame) async {
    setState(() => _saving = true);
    final boundary = _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final shot = await boundary.toImage(pixelRatio: _outputSize / frame);
    final data = await shot.toByteData(format: ui.ImageByteFormat.png);
    if (!mounted) return;
    Navigator.of(context).pop(data?.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.ink,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final frame = math.min(box.maxWidth - AppSpacing.lg * 2, box.maxHeight - 260);
            _centerOnce(frame);
            final cover = _coverSize(frame);
            final radius = frame / 3; // mesma proporção do avatar (24 em 72)

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 16, AppSpacing.lg, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Cancelar',
                        onPressed: _saving ? null : () => Navigator.of(context).pop(),
                        icon: Icon(LucideIcons.x, color: colors.textOnInk),
                      ),
                      const SizedBox(width: 6),
                      Text('Ajustar foto', style: AppTypography.screenTitle.on(colors.textOnInk)),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SizedBox.square(
                      dimension: frame,
                      child: Stack(
                        children: [
                          // O que fica dentro do quadro é o que vira a foto.
                          RepaintBoundary(
                            key: _boundaryKey,
                            child: ClipRect(
                              child: InteractiveViewer(
                                transformationController: _controller,
                                constrained: false,
                                minScale: 1,
                                maxScale: 5,
                                boundaryMargin: EdgeInsets.zero,
                                child: Image.memory(
                                  widget.bytes,
                                  width: cover.width,
                                  height: cover.height,
                                  fit: BoxFit.cover,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                          ),
                          // Máscara: escurece fora do quadrado arredondado.
                          IgnorePointer(
                            child: CustomPaint(
                              size: Size.square(frame),
                              painter: _MaskPainter(radius: radius, color: colors.ink.withValues(alpha: 0.6)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.move, size: 15, color: colors.mutedOnInk),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Arraste pra enquadrar e use dois dedos pra dar zoom.',
                          textAlign: TextAlign.center,
                          style: AppTypography.metaSmall.on(colors.mutedOnInk),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 20, AppSpacing.lg, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Cancelar',
                          variant: AppButtonVariant.ghostOnInk,
                          height: 52,
                          onPressed: _saving ? null : () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          label: 'Usar foto',
                          icon: LucideIcons.check,
                          height: 52,
                          loading: _saving,
                          onPressed: _saving ? null : () => _confirm(frame),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Escurece o quadro todo menos o quadrado arredondado do recorte e desenha
/// uma borda fina nele.
class _MaskPainter extends CustomPainter {
  _MaskPainter({required this.radius, required this.color});

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(hole);
    canvas.drawPath(outside, Paint()..color = color);
    canvas.drawRRect(
      hole.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant _MaskPainter oldDelegate) => oldDelegate.radius != radius || oldDelegate.color != color;
}
