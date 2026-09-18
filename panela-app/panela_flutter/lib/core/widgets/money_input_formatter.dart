import 'package:flutter/services.dart';

/// `TextInputFormatter` de valor monetário: trata o texto digitado como
/// centavos (o dígito mais à direita sempre é o centavo), formata com
/// separador de milhar `.` e decimal `,` — o padrão "cursor sempre no fim"
/// usado em campos de dinheiro (Nova despesa 1c: valor total + cotas por
/// membro). Reaproveitável por qualquer campo de dinheiro futuro.
class CentsInputFormatter extends TextInputFormatter {
  const CentsInputFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final formatted = formatCentsDigits(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Converte uma string de dígitos puros (ex: `"123456"`) no valor em reais
/// que ela representa (ex: `1234.56`) — dígitos são sempre lidos da direita
/// para a esquerda como centavos.
double centsDigitsToValue(String digits) {
  if (digits.isEmpty) return 0;
  final cents = int.tryParse(digits) ?? 0;
  return cents / 100;
}

/// Formata uma string de dígitos puros como `"1.234,56"` (sem prefixo `R$`
/// — quem chama decide se mostra o prefixo separado, como o herói de Nova
/// despesa faz).
String formatCentsDigits(String digits) {
  final value = centsDigitsToValue(digits);
  final cents = (value * 100).round();
  final reaisPart = (cents ~/ 100).toString();
  final centsPart = (cents % 100).abs().toString().padLeft(2, '0');

  final buffer = StringBuffer();
  for (var i = 0; i < reaisPart.length; i++) {
    final posFromEnd = reaisPart.length - i;
    buffer.write(reaisPart[i]);
    if (posFromEnd > 1 && posFromEnd % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${buffer.toString()},$centsPart';
}

/// Extrai só os dígitos de um valor já formatado (`"1.234,56"` → `"123456"`)
/// — usado para inicializar um controller a partir de um `double` (ex: ao
/// trocar de modo de divisão e recalcular a cota default de cada membro).
String digitsFromValue(double value) {
  final cents = (value * 100).round().clamp(0, 999999999);
  return cents.toString();
}
