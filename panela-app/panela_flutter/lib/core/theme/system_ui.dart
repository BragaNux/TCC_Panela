import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Estilo da status bar (Android) sobre o `paper` do tema — o que fica
/// atrás dela na maioria das telas, porque os headers `ink` moram dentro
/// de um `SafeArea(bottom: false)` e começam *abaixo* da status bar.
/// Ícones escuros no claro (creme), claros no escuro. Fundo transparente.
///
/// Achado do piloto de usabilidade: com ícones sempre claros (premissa de
/// que "toda tela abre numa faixa `ink`"), relógio e bateria sumiam sobre o
/// creme em todas as telas do tema claro.
SystemUiOverlayStyle statusBarStyleFor(Brightness themeBrightness) {
  final base = themeBrightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
  return base.copyWith(statusBarColor: Colors.transparent);
}

/// Pra telas full-bleed que pintam a faixa `ink` (escura nos dois temas)
/// atrás da status bar — hoje só o Login.
final SystemUiOverlayStyle statusBarOverInk = SystemUiOverlayStyle.light.copyWith(
  statusBarColor: Colors.transparent,
);
