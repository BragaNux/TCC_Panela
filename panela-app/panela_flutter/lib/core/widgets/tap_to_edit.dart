import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Toque em qualquer parte da caixa de um campo abre a edição (autor, 31/10:
/// depois de digitar e fechar o teclado, só tocar em cima do texto abria de
/// novo; o resto da caixa não fazia nada).
///
/// Acha o campo de texto dentro de [child], abre o teclado mesmo que ele já
/// esteja focado (o caso do "fechei o teclado no voltar") e põe o cursor no
/// fim do texto. Toque direto no texto continua com o comportamento normal
/// (o cursor vai onde se tocou).
class TapToEdit extends StatelessWidget {
  const TapToEdit({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => editFieldIn(context) : null,
      child: child,
    );
  }

  /// Abre o primeiro campo de texto abaixo de [context].
  static void editFieldIn(BuildContext context) {
    EditableTextState? found;
    void visit(Element e) {
      if (found != null) return;
      if (e is StatefulElement && e.state is EditableTextState) {
        found = e.state as EditableTextState;
        return;
      }
      e.visitChildren(visit);
    }

    context.visitChildElements(visit);
    final state = found;
    if (state == null || state.widget.readOnly) return;
    state.requestKeyboard();
    final c = state.widget.controller;
    c.selection = TextSelection.collapsed(offset: c.text.length);
  }
}

/// Foca [node] e garante o teclado aberto: `requestFocus` num campo que já
/// tem foco (teclado fechado no voltar) não reabre o teclado sozinho.
void focusAndShowKeyboard(FocusNode node) {
  if (node.hasFocus) {
    SystemChannels.textInput.invokeMethod<void>('TextInput.show');
  } else {
    node.requestFocus();
  }
}
