import 'package:flutter/material.dart';

/// Escala de espaçamento, raio e sombra do Panela, portada do handoff de
/// redesign. Mantém os mesmos números usados no app RN para que qualquer
/// print/tela comparada com `Panela Redesenho.dc.html` bata pixel a pixel.
class AppSpacing {
  const AppSpacing._();

  static const xs = 6.0;
  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 20.0;
  static const xl = 28.0;

  /// Padding padrão de tela.
  static const screenPadding = EdgeInsets.all(lg);

  /// Alvo mínimo de toque (altura de botão, linha de lista etc.).
  static const minTouchTarget = 44.0;
}

class AppRadius {
  const AppRadius._();

  static const chip = 11.0;
  static const input = 14.0;
  static const card = 16.0;
  static const button = 15.0;
  static const sheet = 32.0;
  static const avatar = 13.0;
  static const pill = 999.0;
}

/// Sombra única e discreta do design system — nunca colorida, a borda
/// `line`/`lineStrong` é que separa cartão de fundo, a sombra só ajuda no
/// iOS/light mode.
const appCardShadow = [
  BoxShadow(
    color: Color(0x0D1B1D18), // #1b1d18 a 5% de opacidade
    blurRadius: 6,
    offset: Offset(0, 2),
  ),
];
