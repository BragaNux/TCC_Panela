import 'package:flutter/services.dart';

/// `TextInputFormatter` de valor monetário com **entrada natural em reais**:
/// os dígitos digitados são reais (`"600"` → `600`), e a vírgula (ou um
/// ponto digitado pelo usuário) abre os centavos, com no máximo 2 casas
/// (`"600,5"` → `600,50` ao interpretar). Enquanto digita, o texto é
/// reformatado com separador de milhar (`"1250,75"` → `"1.250,75"`) e o
/// cursor é mantido logo depois do mesmo dígito em que estava.
///
/// Substituiu o antigo `CentsInputFormatter` (que preenchia pelos centavos:
/// `"600"` virava `R$ 6,00`) — o piloto de usabilidade mostrou que as
/// pessoas digitam o valor "como falam" e gravavam 100x menos.
///
/// Usado nos campos de dinheiro da Nova despesa (1c: valor total e cotas
/// "Valor fixo") e do Planejamento (orçamento, envelopes, sugestões da IA).
/// Para ler o valor use [parseMoneyInput]; para preencher um campo a partir
/// de um `double`, [formatMoneyInput].
class MoneyInputFormatter extends TextInputFormatter {
  const MoneyInputFormatter({this.maxIntegerDigits = 9});

  /// Limite de dígitos da parte inteira (9 = até R$ 999.999.999).
  final int maxIntegerDigits;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    var cursor = newValue.selection.isValid ? newValue.selection.end : text.length;
    cursor = cursor.clamp(0, text.length);

    // Backspace logo depois de um separador de milhar: apagar só o "."
    // não mudaria nada (ele voltaria na reformatação) — apaga o dígito
    // antes dele, que é o que a pessoa quis.
    if (oldValue.text.length - text.length == 1 && cursor > 0) {
      final removedIndex = cursor;
      if (removedIndex < oldValue.text.length &&
          oldValue.text[removedIndex] == '.' &&
          text == oldValue.text.substring(0, removedIndex) + oldValue.text.substring(removedIndex + 1)) {
        text = text.substring(0, cursor - 1) + text.substring(cursor);
        cursor -= 1;
      }
    }

    // Trecho inserido nesta edição (digitado ou colado): só nele um "." pode
    // significar vírgula decimal — no resto do texto, "." é sempre o
    // separador de milhar que este próprio formatter colocou.
    final prefixLen = _commonPrefixLength(oldValue.text, text);
    final maxSuffix = (text.length - prefixLen).clamp(0, oldValue.text.length - prefixLen);
    final suffixLen = _commonSuffixLength(oldValue.text, text, maxSuffix);
    final insertedStart = prefixLen;
    final insertedEnd = text.length - suffixLen;
    final inserted = text.substring(insertedStart, insertedEnd);
    final restHasComma = text.substring(0, insertedStart).contains(',') || text.substring(insertedEnd).contains(',');
    final insertedDecimalDot = _decimalDotIndexIn(inserted, otherCommaPresent: restHasComma);

    // Caracteres significativos (dígitos e a vírgula decimal), marcando
    // quais estavam antes do cursor.
    final chars = <_Sig>[];
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      final beforeCursor = i < cursor;
      if (_isDigit(c)) {
        chars.add(_Sig(c, beforeCursor));
      } else if (c == ',') {
        chars.add(_Sig(',', beforeCursor));
      } else if (c == '.' && insertedDecimalDot != null && i == insertedStart + insertedDecimalDot) {
        chars.add(_Sig(',', beforeCursor));
      }
    }

    // Só a primeira vírgula vale.
    final commaIndex = chars.indexWhere((s) => s.char == ',');
    if (commaIndex >= 0) {
      for (var i = chars.length - 1; i > commaIndex; i--) {
        if (chars[i].char == ',') chars.removeAt(i);
      }
    }

    var intPart = commaIndex >= 0 ? chars.sublist(0, commaIndex) : [...chars];
    var decPart = commaIndex >= 0 ? chars.sublist(commaIndex + 1) : <_Sig>[];
    final comma = commaIndex >= 0 ? chars[commaIndex] : null;

    // Zeros à esquerda ("007" → "7"), mas "0" sozinho fica.
    while (intPart.length > 1 && intPart.first.char == '0') {
      intPart.removeAt(0);
    }
    if (intPart.length > maxIntegerDigits) {
      intPart = intPart.sublist(0, maxIntegerDigits);
    }
    if (decPart.length > 2) {
      decPart = decPart.sublist(0, 2);
    }
    // ",5" vira "0,5" — o zero herda a posição da vírgula em relação ao cursor.
    if (intPart.isEmpty && comma != null) {
      intPart = [_Sig('0', comma.beforeCursor)];
    }

    if (intPart.isEmpty && comma == null) {
      return const TextEditingValue(text: '', selection: TextSelection.collapsed(offset: 0));
    }

    // Monta o texto formatado e acha a posição do cursor: logo depois do
    // último caractere significativo que estava antes dele.
    final buffer = StringBuffer();
    var newCursor = 0;
    for (var i = 0; i < intPart.length; i++) {
      final posFromEnd = intPart.length - i;
      buffer.write(intPart[i].char);
      if (intPart[i].beforeCursor) newCursor = buffer.length;
      if (posFromEnd > 1 && posFromEnd % 3 == 1) buffer.write('.');
    }
    if (comma != null) {
      buffer.write(',');
      if (comma.beforeCursor) newCursor = buffer.length;
      for (final d in decPart) {
        buffer.write(d.char);
        if (d.beforeCursor) newCursor = buffer.length;
      }
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newCursor.clamp(0, formatted.length)),
    );
  }

  /// Dentro do trecho inserido, qual "." é vírgula decimal (índice) — ou
  /// `null` se nenhum. Um "." digitado sozinho vira decimal se o texto ainda
  /// não tem vírgula; num texto colado, "." só é decimal se for o único e
  /// tiver no máximo 2 dígitos depois (`"1250.75"`), senão é milhar
  /// (`"1.250"`, `"1.250,75"`).
  static int? _decimalDotIndexIn(String inserted, {required bool otherCommaPresent}) {
    if (otherCommaPresent || inserted.contains(',')) return null;
    final first = inserted.indexOf('.');
    if (first < 0 || first != inserted.lastIndexOf('.')) return null;
    final after = inserted.substring(first + 1).replaceAll(RegExp(r'[^0-9]'), '');
    if (after.length > 2) return null;
    return first;
  }

  static bool _isDigit(String c) => c.codeUnitAt(0) >= 0x30 && c.codeUnitAt(0) <= 0x39;

  static int _commonPrefixLength(String a, String b) {
    final n = a.length < b.length ? a.length : b.length;
    var i = 0;
    while (i < n && a[i] == b[i]) {
      i++;
    }
    return i;
  }

  static int _commonSuffixLength(String a, String b, int max) {
    var i = 0;
    while (i < max && a[a.length - 1 - i] == b[b.length - 1 - i]) {
      i++;
    }
    return i;
  }
}

class _Sig {
  _Sig(this.char, this.beforeCursor);
  final String char;
  final bool beforeCursor;
}

/// Lê o valor em reais de um texto no formato do [MoneyInputFormatter]
/// (`"1.250,75"` → `1250.75`, `"600"` → `600`, `"600,5"` → `600.5`).
/// Vazio ou inválido → `0`.
double parseMoneyInput(String text) {
  final cleaned = text.replaceAll(RegExp(r'[^0-9,]'), '');
  if (cleaned.isEmpty) return 0;
  final commaIndex = cleaned.indexOf(',');
  final intPart = commaIndex < 0 ? cleaned : cleaned.substring(0, commaIndex);
  var decPart = commaIndex < 0 ? '' : cleaned.substring(commaIndex + 1).replaceAll(',', '');
  if (decPart.length > 2) decPart = decPart.substring(0, 2);
  final reais = int.tryParse(intPart.isEmpty ? '0' : intPart) ?? 0;
  final cents = decPart.isEmpty ? 0 : int.parse(decPart.padRight(2, '0'));
  return reais + cents / 100;
}

/// `true` se o campo está vazio (nenhum dígito) — pra distinguir "não
/// preenchido" de "zero" (ex: orçamento total opcional).
bool isMoneyInputEmpty(String text) => !RegExp(r'[0-9]').hasMatch(text);

/// Formata um valor para preencher um campo de dinheiro: `1250.5` →
/// `"1.250,50"` (sempre 2 casas, sem prefixo `R$`). Também serve só pra
/// exibir (ex: cota "Igual" da 1c).
String formatMoneyInput(double value) {
  final cents = (value * 100).round().abs();
  final reaisPart = (cents ~/ 100).toString();
  final centsPart = (cents % 100).toString().padLeft(2, '0');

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
