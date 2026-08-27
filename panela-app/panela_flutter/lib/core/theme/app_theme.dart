import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Monta os `ThemeData` claro/escuro do app a partir dos tokens em
/// [AppColors] e [AppTypography].
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.paper,
      fontFamily: AppTypography.body.fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.receber,
        brightness: brightness,
        primary: colors.receber,
        error: colors.pagar,
        surface: colors.surface,
      ),
      extensions: [colors],
      dividerColor: colors.divider,
      textTheme: TextTheme(
        bodyMedium: AppTypography.body.on(colors.textBody),
        titleLarge: AppTypography.screenTitle.on(colors.text),
      ),
    );
  }
}
