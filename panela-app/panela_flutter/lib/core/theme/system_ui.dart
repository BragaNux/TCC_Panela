import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Estilo padrão da status bar (Android) — o do `builder` do `MaterialApp`,
/// valendo pra qualquer tela que **não** tenha header `ink` atrás dela:
/// splash/bootstrap, estados de carregando/erro sem header (fundo `paper`).
/// Ícones escuros no claro (creme), claros no escuro. Fundo transparente.
///
/// As telas com header `ink` (todas as internas, via `InkHeaderLayout`, e o
/// Login) pintam o `ink` atrás da status bar e sobrescrevem com
/// [statusBarOverInk]. Histórico: no lote B do piloto os headers ficavam
/// dentro de `SafeArea` (status bar sobre o `paper`) e o padrão era este
/// estilo do tema; nas prints finais isso virou uma faixa creme acima do
/// header no tema claro — os headers passaram a ir até o topo.
SystemUiOverlayStyle statusBarStyleFor(Brightness themeBrightness) {
  final base = themeBrightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
  return base.copyWith(statusBarColor: Colors.transparent);
}

/// Pra telas que pintam a faixa `ink` (escura nos dois temas) atrás da
/// status bar — ícones claros. Usado pelo `InkHeaderLayout` (todas as telas
/// internas) e pelo Login.
final SystemUiOverlayStyle statusBarOverInk = SystemUiOverlayStyle.light.copyWith(
  statusBarColor: Colors.transparent,
);
