import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_haptics.dart';

/// Tom de uma mensagem de rodapé.
enum SnackTone {
  /// Deu certo (salvou, copiou, enviou). Ícone de check + toque leve.
  success,

  /// Não deu (erro de rede, regra do backend). Ícone de alerta + toque médio.
  error,

  /// Só informa (ex.: "Bruna ainda não cadastrou uma chave Pix").
  info,
}

/// O `SnackBar` do app: ícone pelo [SnackTone] antes do texto, então dá pra
/// saber de relance se foi sucesso ou erro, e o retorno tátil combinando.
/// O visual (faixa `ink`, flutuante, cantos 13) vem do `snackBarTheme`.
///
/// Uma mensagem nova substitui a que estiver na tela, em vez de entrar na
/// fila: a resposta do último toque aparece na hora.
class AppSnackBar {
  const AppSnackBar._();

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context,
    String message, {
    SnackTone tone = SnackTone.info,
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
  }) {
    return showOn(ScaffoldMessenger.of(context), message, tone: tone, action: action, duration: duration);
  }

  /// Igual a [show], pra quem guardou o `ScaffoldMessengerState` antes de um
  /// `await` (o `context` pode não existir mais quando a resposta chega).
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showOn(
    ScaffoldMessengerState messenger,
    String message, {
    SnackTone tone = SnackTone.info,
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
  }) {
    switch (tone) {
      case SnackTone.success:
        AppHaptics.success();
      case SnackTone.error:
        AppHaptics.error();
      case SnackTone.info:
        break;
    }

    final context = messenger.context;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // No claro a faixa é `ink`: os tons claros do tema escuro (#4ec294,
    // #e98b64) são os que leem bem sobre ela; no escuro, os do próprio tema.
    final onInk = isDark ? colors : AppColors.dark;
    final (IconData icon, Color iconColor) = switch (tone) {
      SnackTone.success => (LucideIcons.circleCheck, onInk.receber),
      SnackTone.error => (LucideIcons.circleAlert, onInk.pagar),
      SnackTone.info => (LucideIcons.info, isDark ? colors.textMuted : colors.mutedOnInk),
    };

    messenger.hideCurrentSnackBar();
    return messenger.showSnackBar(
      SnackBar(
        duration: duration,
        action: action,
        // Desde o Flutter 3.27 um aviso com botão fica na tela até alguém
        // tocar (`persist` vira true sozinho); o autor viu o "Despesa salva ·
        // Ver" nunca sumir. Aqui todo aviso some no tempo dele.
        persist: false,
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}
