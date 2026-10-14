import 'package:flutter/services.dart';

/// Retorno tátil do Panela: três tipos só, sempre ligados a um gesto da
/// pessoa (nunca a um carregamento ou a algo que o app fez sozinho). No
/// Android o sistema respeita a opção "Vibração ao tocar" do aparelho.
class AppHaptics {
  const AppHaptics._();

  /// Troca de seleção: aba, segmentado, chip, checkbox, switch.
  static void selection() => HapticFeedback.selectionClick();

  /// Ação concluída: entrou, salvou a despesa, copiou o Pix, marcou como pago.
  static void success() => HapticFeedback.lightImpact();

  /// A tentativa não passou por causa do que foi digitado (senha errada,
  /// campo obrigatório vazio).
  static void error() => HapticFeedback.mediumImpact();
}
