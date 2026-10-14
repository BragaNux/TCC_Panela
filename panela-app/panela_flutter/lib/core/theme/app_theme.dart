import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Monta os `ThemeData` claro/escuro do app a partir dos tokens em
/// [AppColors] e [AppTypography].
///
/// As telas leem cor por `context.colors` (a `ThemeExtension`), então o que
/// está aqui cobre o que **não** passa por lá: os widgets Material usados
/// "crus" (`SnackBar`, `Dialog`, `showModalBottomSheet`, `Tooltip`,
/// `ListTile` do menu "⋯", `Switch` do style guide, seleção de texto,
/// `RefreshIndicator`/`CircularProgressIndicator` sem cor explícita) e as
/// cores base do `Scaffold`/`ColorScheme`. Sem isso, o Material 3 pinta
/// esses widgets com a paleta derivada da seed (lilás/roxo no escuro), não
/// com os tokens.
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: colors.receber,
      brightness: brightness,
      primary: colors.receber,
      onPrimary: colors.textOnInk,
      secondary: colors.ia,
      error: colors.pagar,
      onError: colors.textOnInk,
      surface: colors.surface,
      onSurface: colors.text,
      onSurfaceVariant: colors.textBody,
      outline: colors.lineStrong,
      outlineVariant: colors.line,
      // Sem tint de elevação: no design a borda `line` é quem separa cartão
      // de fundo, não uma camada translúcida de `primary`.
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [colors],
      fontFamily: AppTypography.body.fontFamily,
      scaffoldBackgroundColor: colors.paper,
      canvasColor: colors.paper,
      cardColor: colors.surface,
      dividerColor: colors.divider,
      dividerTheme: DividerThemeData(color: colors.divider, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: colors.textBody),
      textTheme: TextTheme(
        bodyMedium: AppTypography.body.on(colors.textBody),
        titleLarge: AppTypography.screenTitle.on(colors.text),
      ),
      // Cursor/seleção `receber` em qualquer `TextField` (os headers editáveis
      // de 1c/1h e a busca de 1e usam `TextField` cru, não `AppInput`).
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.receber,
        selectionColor: colors.receber.withValues(alpha: 0.3),
        selectionHandleColor: colors.receber,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: AppTypography.input.on(colors.textMuted),
        labelStyle: AppTypography.meta.on(colors.textBody),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: isDark ? BorderSide(color: colors.line) : BorderSide.none,
        ),
        titleTextStyle: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
        contentTextStyle: AppTypography.body.on(colors.textBody),
      ),
      // Calendário e relógio do evento: fundo `surface` como os outros
      // diálogos (o padrão do Material 3 tingia de verde pelo seed).
      datePickerTheme: DatePickerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        headerForegroundColor: colors.text,
        dividerColor: colors.line,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
      ),
      // `SnackBar`: no claro é a faixa `ink` clássica; no escuro `ink` some
      // sobre `paper`, então vira `surfaceAlt` com borda `lineStrong` (a
      // borda é quem separa, mesma regra dos cartões).
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? colors.surfaceAlt : colors.ink,
        contentTextStyle: AppTypography.body.on(isDark ? colors.text : colors.textOnInk),
        // No claro o SnackBar é `ink`: o verde #0e6b4d some ali (~2:1) — usa
        // o verde claro do tema escuro, o mesmo que o handoff põe sobre `ink`.
        actionTextColor: isDark ? colors.receber : AppColors.dark.receber,
        behavior: SnackBarBehavior.floating,
        // Mesmo respiro lateral dos cartões, sem sombra pesada do Material.
        elevation: 2,
        insetPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip + 2),
          side: isDark ? BorderSide(color: colors.lineStrong) : BorderSide.none,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? colors.surfaceAlt : colors.ink,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: isDark ? Border.all(color: colors.lineStrong) : null,
        ),
        textStyle: AppTypography.listRowSub.on(isDark ? colors.text : colors.textOnInk),
      ),
      listTileTheme: ListTileThemeData(iconColor: colors.textBody, textColor: colors.text),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.receber,
        linearTrackColor: colors.surfaceAlt,
        circularTrackColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(colors.surface),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? colors.receber : colors.lineStrong,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: colors.receber)),
      // Uma transição só pro app inteiro (ver `PanelaPageTransitionsBuilder`):
      // modal sobe de baixo, rota empilhada entra da direita com fade curto.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PanelaPageTransitionsBuilder(),
          TargetPlatform.iOS: PanelaPageTransitionsBuilder(),
          TargetPlatform.macOS: PanelaPageTransitionsBuilder(),
          TargetPlatform.windows: PanelaPageTransitionsBuilder(),
          TargetPlatform.linux: PanelaPageTransitionsBuilder(),
          TargetPlatform.fuchsia: PanelaPageTransitionsBuilder(),
        },
      ),
      splashColor: colors.text.withValues(alpha: 0.06),
      highlightColor: colors.text.withValues(alpha: 0.04),
    );
  }
}
