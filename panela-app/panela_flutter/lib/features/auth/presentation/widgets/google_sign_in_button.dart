import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../legal/terms_screen.dart';
import 'terms_consent.dart';

/// "Continuar com Google": fundo claro com o "G" colorido, como o Google pede
/// nos botões de login. Sobre a faixa escura ([onInk]) é o fundo `surface`;
/// sobre o papel, contornado.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed, this.busy = false, this.onInk = false});

  final VoidCallback? onPressed;
  final bool busy;
  final bool onInk;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null && !busy;
    return Semantics(
      button: true,
      label: 'Continuar com Google',
      child: Opacity(
        opacity: enabled || busy ? 1 : 0.6,
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? onPressed : null,
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: onInk ? null : Border.all(color: colors.lineStrong),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(colors.text)),
                    )
                  else
                    const GoogleLogo(size: 20),
                  const SizedBox(width: 12),
                  ExcludeSemantics(
                    child: Text(
                      'Continuar com Google',
                      style: AppTypography.listRowSub.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: colors.text),
                    ),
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

/// O "G" do Google em quatro cores, desenhado (sem imagem no app).
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size, child: CustomPaint(painter: _GooglePainter()));
}

class _GooglePainter extends CustomPainter {
  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * 0.2;
    final r = (size.width - w) / 2;
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: r);
    double rad(double deg) => deg * math.pi / 180;
    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;

    canvas.drawArc(rect, rad(-40), rad(85), false, arc(_blue));
    canvas.drawArc(rect, rad(45), rad(85), false, arc(_green));
    canvas.drawArc(rect, rad(130), rad(75), false, arc(_yellow));
    canvas.drawArc(rect, rad(205), rad(110), false, arc(_red));
    // A barra do G, do centro até a borda direita.
    canvas.drawRect(Rect.fromLTRB(c.dx, c.dy - w / 2, c.dx + r + w / 2, c.dy + w / 2), Paint()..color = _blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// "Ou" entre o formulário e o botão do Google.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(child: Divider(color: colors.line, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('ou', style: AppTypography.listRowSub.on(colors.textMuted)),
        ),
        Expanded(child: Divider(color: colors.line, height: 1)),
      ],
    );
  }
}

/// Primeira entrada pelo Google (a conta ainda não existe): mesma regra do
/// cadastro, a conta só é criada com o aceite dos Termos. Devolve `true` se
/// a pessoa aceitou.
Future<bool?> showGoogleTermsDialog(BuildContext context) {
  var accepted = false;
  var tried = false;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      return StatefulBuilder(
        builder: (context, setState) => Dialog(
          backgroundColor: colors.surface,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const GoogleLogo(size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Criar sua conta',
                        style: AppTypography.listRowName.copyWith(fontSize: 17).on(colors.text),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'É a primeira vez desta conta do Google no Panela. Pra criar sua conta, '
                  'leia e aceite os Termos.',
                  style: AppTypography.body.copyWith(fontSize: 13.5, height: 1.4, color: colors.textBody),
                ),
                const SizedBox(height: 12),
                TermsConsent(
                  accepted: accepted,
                  showError: tried && !accepted,
                  onChanged: (v) => setState(() => accepted = v),
                  onOpenTerms: () => TermsScreen.open(context),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Cancelar',
                        variant: AppButtonVariant.outline,
                        height: 48,
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: 'Criar conta',
                        height: 48,
                        onPressed: () {
                          if (!accepted) {
                            setState(() => tried = true);
                            return;
                          }
                          Navigator.of(dialogContext).pop(true);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
