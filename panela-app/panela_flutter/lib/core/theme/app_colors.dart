import 'package:flutter/material.dart';

/// Design tokens de cor do Panela, portados de
/// `design_handoff_panela_redesign/Panela Handoff Dev.dc.html`.
///
/// Regra semântica não negociável: verde (`receber`) só aparece em dinheiro
/// a receber, marca e ação primária. Nunca em header, fundo de tela ou
/// valor neutro.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.paper,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.inkAlt,
    required this.line,
    required this.lineStrong,
    required this.tonal,
    required this.divider,
    required this.text,
    required this.textBody,
    required this.textMuted,
    required this.textOnInk,
    required this.mutedOnInk,
    required this.receber,
    required this.receberSolid,
    required this.receberBg,
    required this.pagar,
    required this.pagarBg,
    required this.ia,
    required this.iaBg,
    required this.share,
    required this.inkEdge,
  });

  /// Fundo de tela.
  final Color paper;

  /// Fundo de cartão.
  final Color surface;

  /// Chip, avatar neutro, aba inativa, ícone-bubble.
  final Color surfaceAlt;

  /// Faixa de header, botão escuro, texto forte.
  final Color ink;

  /// Botão/chip secundário sobre a faixa `ink` (ex: botão de voltar).
  final Color inkAlt;

  /// Borda de cartão.
  final Color line;

  /// Borda de input e de botão secundário.
  final Color lineStrong;

  /// Fundo do botão secundário (preenchido, sem contorno): areia quente que
  /// se destaca do cartão e do fundo sem parecer desabilitado (autor, 02/11;
  /// o `lineStrong` cheio ficava cinza e "sujo").
  final Color tonal;

  /// Separador interno de cartão.
  final Color divider;

  /// Texto principal.
  final Color text;

  /// Texto corrido.
  final Color textBody;

  /// Rótulo, metadado.
  final Color textMuted;

  /// Texto sobre `ink`.
  final Color textOnInk;

  /// Subtítulo sobre `ink`.
  final Color mutedOnInk;

  /// Valor a receber, marca, ação primária (texto/ícone/borda).
  final Color receber;

  /// **Preenchimento** de ação primária com texto claro por cima (botão
  /// primário, avatar "Você", checkbox marcado, botão `user-plus` de Amigos).
  /// No claro é o próprio `receber`; no escuro **continua** o verde profundo
  /// `#0e6b4d` — é o que o frame 1d (tema escuro) faz no "Copiar Pix":
  /// `#4ec294` com texto claro por cima fica em ~1.9:1 de contraste.
  final Color receberSolid;

  /// Fundo de estado positivo.
  final Color receberBg;

  /// Valor a pagar, alerta financeiro.
  final Color pagar;

  /// Fundo de estado negativo.
  final Color pagarBg;

  /// Cor de IA (uso raro).
  final Color ia;

  /// Fundo de bloco de IA.
  final Color iaBg;

  /// Segmentos da barra de participação (`ShareBar`), cíclica.
  final List<Color> share;

  /// Borda inferior da faixa `ink` de header. No escuro `ink` (#0f100c) e
  /// `paper` (#191a15) quase se confundem, então o frame 1d separa os dois
  /// com `#2b2d24`; no claro o contraste já faz isso e a borda é transparente.
  final Color inkEdge;

  /// Decoração pronta da faixa `ink` (cor + [inkEdge]) — use no `Container`
  /// de qualquer header em vez de `color: colors.ink`.
  BoxDecoration get inkHeader => BoxDecoration(
        color: ink,
        border: Border(bottom: BorderSide(color: inkEdge)),
      );

  static const light = AppColors(
    paper: Color(0xFFF4F1EA),
    surface: Color(0xFFFFFEFB),
    surfaceAlt: Color(0xFFF0EDE3),
    ink: Color(0xFF1B1D18),
    inkAlt: Color(0xFF26281F),
    line: Color(0xFFE2DED3),
    lineStrong: Color(0xFFD8D4C8),
    tonal: Color(0xFFECE5D4),
    divider: Color(0xFFF0EDE3),
    text: Color(0xFF1B1D18),
    textBody: Color(0xFF4B4E46),
    textMuted: Color(0xFF85887D),
    textOnInk: Color(0xFFF4F1EA),
    mutedOnInk: Color(0xFF8E9186),
    receber: Color(0xFF0E6B4D),
    receberSolid: Color(0xFF0E6B4D),
    receberBg: Color(0xFFDFEEE4),
    pagar: Color(0xFFB0472A),
    pagarBg: Color(0xFFF7E4DC),
    ia: Color(0xFF5C4BB5),
    iaBg: Color(0xFFE9E5F8),
    share: [
      Color(0xFF0E6B4D),
      Color(0xFF3F8F6D),
      Color(0xFF79B39A),
      Color(0xFFA9CDBA),
      Color(0xFFCFE0D6),
      Color(0xFFE6EDE8),
    ],
    inkEdge: Color(0x00000000),
  );

  static const dark = AppColors(
    paper: Color(0xFF191A15),
    surface: Color(0xFF22241D),
    surfaceAlt: Color(0xFF2B2D24),
    ink: Color(0xFF0F100C),
    inkAlt: Color(0xFF26281F),
    line: Color(0xFF33362C),
    lineStrong: Color(0xFF3D4036),
    tonal: Color(0xFF36382F),
    divider: Color(0xFF2B2D24),
    text: Color(0xFFF0EEE6),
    textBody: Color(0xFFC7C9BF),
    textMuted: Color(0xFF82857A),
    textOnInk: Color(0xFFF4F1EA),
    mutedOnInk: Color(0xFF8E9186),
    receber: Color(0xFF4EC294),
    receberSolid: Color(0xFF0E6B4D),
    receberBg: Color(0xFF14251D),
    pagar: Color(0xFFE98B64),
    pagarBg: Color(0xFF3A2419),
    ia: Color(0xFFA795F0),
    iaBg: Color(0xFF241F38),
    // Rampa derivada de `receber` escuro (#4ec294) em 6 passos, como a clara
    // deriva de #0e6b4d. O handoff não fixa estes valores; a rampa anterior
    // terminava em #17352a/#102019, praticamente a cor do cartão (#22241d) —
    // os últimos segmentos do `ShareBar` e os avatares de "Quem pagou o quê"
    // sumiam no escuro. O último passo agora ainda se distingue de `surface`.
    share: [
      Color(0xFF4EC294),
      Color(0xFF3EA67C),
      Color(0xFF318A66),
      Color(0xFF276E52),
      Color(0xFF215741),
      Color(0xFF1E4535),
    ],
    inkEdge: Color(0xFF2B2D24),
  );

  @override
  AppColors copyWith({
    Color? paper,
    Color? surface,
    Color? surfaceAlt,
    Color? ink,
    Color? inkAlt,
    Color? line,
    Color? lineStrong,
    Color? tonal,
    Color? divider,
    Color? text,
    Color? textBody,
    Color? textMuted,
    Color? textOnInk,
    Color? mutedOnInk,
    Color? receber,
    Color? receberSolid,
    Color? receberBg,
    Color? pagar,
    Color? pagarBg,
    Color? ia,
    Color? iaBg,
    List<Color>? share,
    Color? inkEdge,
  }) {
    return AppColors(
      paper: paper ?? this.paper,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      ink: ink ?? this.ink,
      inkAlt: inkAlt ?? this.inkAlt,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      tonal: tonal ?? this.tonal,
      divider: divider ?? this.divider,
      text: text ?? this.text,
      textBody: textBody ?? this.textBody,
      textMuted: textMuted ?? this.textMuted,
      textOnInk: textOnInk ?? this.textOnInk,
      mutedOnInk: mutedOnInk ?? this.mutedOnInk,
      receber: receber ?? this.receber,
      receberSolid: receberSolid ?? this.receberSolid,
      receberBg: receberBg ?? this.receberBg,
      pagar: pagar ?? this.pagar,
      pagarBg: pagarBg ?? this.pagarBg,
      ia: ia ?? this.ia,
      iaBg: iaBg ?? this.iaBg,
      share: share ?? this.share,
      inkEdge: inkEdge ?? this.inkEdge,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      paper: c(paper, other.paper),
      surface: c(surface, other.surface),
      surfaceAlt: c(surfaceAlt, other.surfaceAlt),
      ink: c(ink, other.ink),
      inkAlt: c(inkAlt, other.inkAlt),
      line: c(line, other.line),
      lineStrong: c(lineStrong, other.lineStrong),
      tonal: c(tonal, other.tonal),
      divider: c(divider, other.divider),
      text: c(text, other.text),
      textBody: c(textBody, other.textBody),
      textMuted: c(textMuted, other.textMuted),
      textOnInk: c(textOnInk, other.textOnInk),
      mutedOnInk: c(mutedOnInk, other.mutedOnInk),
      receber: c(receber, other.receber),
      receberSolid: c(receberSolid, other.receberSolid),
      receberBg: c(receberBg, other.receberBg),
      pagar: c(pagar, other.pagar),
      pagarBg: c(pagarBg, other.pagarBg),
      ia: c(ia, other.ia),
      iaBg: c(iaBg, other.iaBg),
      share: [
        for (var i = 0; i < share.length; i++) c(share[i], other.share[i]),
      ],
      inkEdge: c(inkEdge, other.inkEdge),
    );
  }
}

extension AppColorsContext on BuildContext {
  /// Atalho para `Theme.of(context).extension<AppColors>()!`.
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
