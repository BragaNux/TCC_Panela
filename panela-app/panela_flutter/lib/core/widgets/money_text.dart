import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';
import 'motion.dart';

/// Tom semântico de um valor monetário.
enum MoneyTone {
  /// Deriva a cor do sinal do valor: positivo → [MoneyTone.receber],
  /// negativo → [MoneyTone.pagar], zero → [MoneyTone.neutral].
  auto,
  neutral,
  receber,
  pagar,
}

/// Todo valor monetário do app passa por aqui — é o único lugar que sabe
/// formatar `R$`, aplicar Space Grotesk com `tabularFigures` e escolher a
/// cor semântica certa (verde = receber, terracota = pagar).
class MoneyText extends StatelessWidget {
  const MoneyText(this.value, {super.key, this.size = 15, this.tone = MoneyTone.auto, this.signed = false, this.style});

  /// Valor em reais (não em centavos).
  final double value;

  /// Tamanho da fonte. Use os tamanhos do handoff conforme o contexto:
  /// 13.5 lista · 15–17 cartão · 19–26 destaque · 40–46 herói.
  final double size;

  final MoneyTone tone;

  /// Se `true`, prefixa `+` para valores positivos (além do `−` padrão
  /// para negativos).
  final bool signed;

  /// Sobrescreve o `TextStyle` base (tamanho e cor continuam controlados
  /// por [size]/[tone] a menos que também sejam definidos aqui).
  final TextStyle? style;

  /// Sinal de menos tipográfico (U+2212), não o hífen.
  static final _minus = String.fromCharCode(0x2212);

  static final _formatter = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$', decimalDigits: 2);

  /// "R$ 1.110,00" — mesmo formato do widget, pra rótulos de texto (botões,
  /// SnackBars) que não podem ser um `MoneyText`. Sempre sem sinal.
  static String format(double value) => _formatter.format(value.abs());

  Color _resolveColor(AppColors colors) {
    switch (tone) {
      case MoneyTone.receber:
        return colors.receber;
      case MoneyTone.pagar:
        return colors.pagar;
      case MoneyTone.neutral:
        return colors.text;
      case MoneyTone.auto:
        if (value > 0) return colors.receber;
        if (value < 0) return colors.pagar;
        return colors.text;
    }
  }

  /// Sinal pelo valor **em centavos** (um -0,004 não vira "−R$ 0,00") e com o
  /// sinal de menos tipográfico (U+2212), da largura do "+": o hífen do
  /// `NumberFormat` é curto e fica colado no "R$".
  static String formatSigned(double value, {bool signed = false}) {
    final cents = (value * 100).round();
    final sign = cents < 0 ? _minus : (signed && cents > 0 ? '+' : '');
    return '$sign${_formatter.format(cents.abs() / 100)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final formatted = formatSigned(value, signed: signed);

    return Text(
      formatted,
      style: AppTypography.moneyCard.copyWith(fontSize: size, color: _resolveColor(colors)).merge(style),
    );
  }
}

/// [MoneyText] que **conta** do valor anterior até o novo quando o valor
/// muda (saldo do Início, totais da panela, planejado/realizado). O primeiro
/// build já mostra o valor certo, sem contar a partir de zero (não atrasa a
/// leitura); a contagem dura [AppMotion.slow] e usa algarismos tabulares
/// (Space Grotesk `tnum`), então a largura não "treme" durante a contagem.
///
/// A cor segue o valor **final** (com [MoneyTone.auto], um saldo que passa
/// de negativo a positivo não pisca de cor no meio do caminho).
class AnimatedMoneyText extends StatelessWidget {
  const AnimatedMoneyText(
    this.value, {
    super.key,
    this.size = 15,
    this.tone = MoneyTone.auto,
    this.signed = false,
    this.style,
    this.countFrom,
  });

  final double value;
  final double size;
  final MoneyTone tone;
  final bool signed;
  final TextStyle? style;

  /// Ver [AnimatedNumber.countFrom]: só o herói do Início usa.
  final double? countFrom;

  @override
  Widget build(BuildContext context) {
    final resolvedTone = tone != MoneyTone.auto
        ? tone
        : value > 0
        ? MoneyTone.receber
        : value < 0
        ? MoneyTone.pagar
        : MoneyTone.neutral;
    return AnimatedNumber(
      value: value,
      countFrom: countFrom,
      builder: (context, v) => MoneyText(
        // Arredonda ao centavo pra não exibir "-0,00" no fim da contagem.
        (v * 100).roundToDouble() / 100,
        size: size,
        tone: resolvedTone,
        signed: signed && value > 0,
        style: style,
      ),
    );
  }
}
