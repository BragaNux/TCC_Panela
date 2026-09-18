import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tipografia do Panela: **Archivo** para interface/texto, **Space Grotesk**
/// para dinheiro e números (sempre com `tabularFigures` e letterSpacing
/// negativo — ver `MoneyText`).
///
/// Os `TextStyle` aqui não fixam `color`; combine com `AppColors` no widget
/// (`style.copyWith(color: context.colors.text)`), já que a mesma
/// hierarquia de tamanho se repete em light/dark.
class AppTypography {
  const AppTypography._();

  static TextStyle _archivo(double size, FontWeight weight, {double? letterSpacing, double? height}) {
    return GoogleFonts.archivo(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle _spaceGrotesk(double size, FontWeight weight, {double letterSpacing = -0.3}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  // ---- Interface (Archivo) ----------------------------------------------

  /// Rótulo maiúsculo pequeno (chip, seção). 11px, letterSpacing 0.6em.
  static final label = _archivo(11, FontWeight.w600, letterSpacing: 0.6);

  /// Rótulo de seção maiúsculo maior (ex: "SEU SALDO ENTRE AMIGOS"). 12px.
  static final overline = _archivo(12, FontWeight.w500, letterSpacing: 0.84);

  /// Metadado / subtítulo pequeno. 12.5px.
  static final metaSmall = _archivo(12.5, FontWeight.w400);

  /// Metadado padrão. 13px.
  static final meta = _archivo(13, FontWeight.w400);

  /// Texto corrido / corpo.
  static final body = _archivo(13.5, FontWeight.w400, height: 1.5);

  /// Nome em lista (ListRow), até 2 linhas.
  static final listRowName = _archivo(14.5, FontWeight.w600, height: 19 / 14.5);

  /// Subtítulo em lista (ListRow), 1 linha.
  static final listRowSub = _archivo(11.5, FontWeight.w400, height: 17 / 11.5);

  /// Legenda à direita de uma linha ("você deve" / "te devem").
  static final listRowTrailingLegend = _archivo(11, FontWeight.w500);

  /// Input de texto.
  static final input = _archivo(15, FontWeight.w400);

  /// Título de tela (dentro do `ScreenHeader`).
  static final screenTitle = _archivo(21, FontWeight.w700, letterSpacing: -0.4, height: 26 / 21);

  /// Título maior sobre a faixa `ink`, até 2 linhas (nome da panela em 1b,
  /// título de 1e/1h). 24px.
  static final screenTitleLarge = _archivo(24, FontWeight.w700, letterSpacing: -0.4, height: 1.2);

  /// Subtítulo de tela (dentro do `ScreenHeader`).
  static final screenSubtitle = _archivo(12.5, FontWeight.w400);

  /// Rótulo maiúsculo do herói de um header `ink` (ex: "TOTAL NA PANELA",
  /// "VALOR TOTAL", "NOME"). 11px/500, mais leve que [label] (11px/600, usado
  /// em chips).
  static final heroLabel = _archivo(11, FontWeight.w500, letterSpacing: 0.6);

  /// Título display grande (ex: headline do login). 30px.
  static final display = _archivo(30, FontWeight.w700, letterSpacing: -0.9);

  // ---- Dinheiro (Space Grotesk) ------------------------------------------

  static final moneyList = _spaceGrotesk(13.5, FontWeight.w700);
  static final moneyCard = _spaceGrotesk(17, FontWeight.w700);
  static final moneyTitle = _spaceGrotesk(26, FontWeight.w700, letterSpacing: -0.2);
  static final moneyHero = _spaceGrotesk(44, FontWeight.w700, letterSpacing: -0.2);

  /// Valor gigante do campo "valor total" em Nova Despesa.
  static final moneyInputHero = _spaceGrotesk(46, FontWeight.w700, letterSpacing: -0.2);
}

extension AppTypographyColor on TextStyle {
  /// Açúcar sintático: `AppTypography.body.on(context.colors.textBody)`.
  TextStyle on(Color color) => copyWith(color: color);
}
