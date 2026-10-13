import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/system_ui.dart';

/// Esqueleto das telas com header `ink` no topo: o [header] vai até o topo
/// da tela (atrás da status bar — handoff: "`paddingTop insets.top+12`") e
/// o [body] ocupa o resto.
///
/// - **Não** coloque esta tela dentro de `SafeArea(top: true)`: o header lê
///   `MediaQuery.paddingOf(context).top` e soma ao próprio padding; dentro
///   de um `SafeArea` esse valor vira 0 e a status bar fica sobre o `paper`.
/// - O [body] recebe o `MediaQuery` sem o padding de topo (o header já
///   consumiu a status bar) — senão um `ListView` sem `padding` explícito
///   somaria a altura da status bar de novo.
/// - Como a faixa atrás da status bar é `ink` (escura nos dois temas), os
///   ícones dela ficam claros aqui ([statusBarOverInk]), sobrescrevendo o
///   estilo do tema definido no `builder` do `MaterialApp`.
///
/// O header é fixo (não rola com o conteúdo), então a área da status bar
/// nunca fica sobre conteúdo claro.
class InkHeaderLayout extends StatelessWidget {
  const InkHeaderLayout({super.key, required this.header, required this.body});

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarOverInk,
      child: Column(
        children: [
          header,
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pra telas cujo herói `ink` **rola** junto com o conteúdo (o Login): mantém
/// uma faixa `ink` fixa atrás da status bar, pra os ícones claros
/// ([statusBarOverInk]) não ficarem sobre o formulário claro quando o herói
/// sai da tela (ex.: teclado aberto).
class InkStatusBarCover extends StatelessWidget {
  const InkStatusBarCover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.paddingOf(context).top,
          child: ColoredBox(color: context.colors.ink),
        ),
      ],
    );
  }
}
