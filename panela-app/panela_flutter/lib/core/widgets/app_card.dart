import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'motion.dart';

/// O `Card` do design system: radius 16, borda `line`, sombra única e
/// discreta (ver [appCardShadow]) — nunca sombra colorida.
///
/// Com [onTap], o cartão encolhe levemente ao toque ([PressScale]) além da
/// tinta do `InkWell`: o retorno tátil de "isto abre alguma coisa".
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(15),
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Borda diferente de `line` (ex.: cartão "não lido" com `receber` 35%).
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.card);

    return PressScale(
      enabled: onTap != null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: borderColor ?? colors.line),
          boxShadow: appCardShadow,
        ),
        child: Material(
          color: colors.surface,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
