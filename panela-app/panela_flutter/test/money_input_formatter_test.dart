// Entrada natural em reais do `MoneyInputFormatter` (correção A4 do piloto
// de usabilidade: o formatter antigo preenchia pelos centavos e "600" virava
// R$ 6,00).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/widgets/money_input_formatter.dart';

const _formatter = MoneyInputFormatter();

/// Simula digitar [input] caractere por caractere, com o cursor no fim.
TextEditingValue _type(String input, {TextEditingValue start = TextEditingValue.empty}) {
  var value = start;
  for (final ch in input.split('')) {
    final cursor = value.selection.isValid ? value.selection.end : value.text.length;
    final text = value.text.substring(0, cursor) + ch + value.text.substring(cursor);
    value = _formatter.formatEditUpdate(
      value,
      TextEditingValue(text: text, selection: TextSelection.collapsed(offset: cursor + 1)),
    );
  }
  return value;
}

TextEditingValue _backspace(TextEditingValue value) {
  final cursor = value.selection.end;
  final text = value.text.substring(0, cursor - 1) + value.text.substring(cursor);
  return _formatter.formatEditUpdate(
    value,
    TextEditingValue(text: text, selection: TextSelection.collapsed(offset: cursor - 1)),
  );
}

void main() {
  group('MoneyInputFormatter', () {
    test('"600" são seiscentos reais', () {
      final v = _type('600');
      expect(v.text, '600');
      expect(parseMoneyInput(v.text), 600.0);
      expect(formatMoneyInput(parseMoneyInput(v.text)), '600,00');
    });

    test('"600,5" → R\$ 600,50', () {
      final v = _type('600,5');
      expect(v.text, '600,5');
      expect(parseMoneyInput(v.text), 600.5);
      expect(formatMoneyInput(parseMoneyInput(v.text)), '600,50');
    });

    test('"1250,75" ganha separador de milhar enquanto digita', () {
      final v = _type('1250,75');
      expect(v.text, '1.250,75');
      expect(v.selection.end, v.text.length);
      expect(parseMoneyInput(v.text), 1250.75);
    });

    test('ponto digitado vira vírgula decimal', () {
      final v = _type('42.5');
      expect(v.text, '42,5');
      expect(parseMoneyInput(v.text), 42.5);
    });

    test('no máximo 2 casas decimais e uma vírgula só', () {
      final v = _type('10,999,');
      expect(v.text, '10,99');
    });

    test('vírgula primeiro vira "0,"', () {
      final v = _type(',5');
      expect(v.text, '0,5');
      expect(parseMoneyInput(v.text), 0.5);
    });

    test('zeros à esquerda somem', () {
      expect(_type('007').text, '7');
    });

    test('apagar até o fim deixa o campo vazio', () {
      var v = _type('1250');
      expect(v.text, '1.250');
      v = _backspace(v);
      expect(v.text, '125');
      v = _backspace(v);
      v = _backspace(v);
      v = _backspace(v);
      expect(v.text, '');
      expect(parseMoneyInput(v.text), 0);
      expect(isMoneyInputEmpty(v.text), isTrue);
    });

    test('apagar o separador de milhar apaga o dígito antes dele', () {
      final start = _type('1250');
      // Cursor logo depois do ".": "1.|250".
      final atDot = start.copyWith(selection: const TextSelection.collapsed(offset: 2));
      final v = _backspace(atDot);
      expect(v.text, '250');
      expect(v.selection.end, 0);
    });

    test('colar texto com R\$ e milhar', () {
      final v = _formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: 'R\$ 1.250,75', selection: TextSelection.collapsed(offset: 11)),
      );
      expect(v.text, '1.250,75');
      expect(parseMoneyInput(v.text), 1250.75);
    });

    test('colar "1250.75" (ponto decimal) e "1.250" (ponto de milhar)', () {
      final decimal = _formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '1250.75', selection: TextSelection.collapsed(offset: 7)),
      );
      expect(decimal.text, '1.250,75');

      final thousands = _formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '1.250', selection: TextSelection.collapsed(offset: 5)),
      );
      expect(thousands.text, '1.250');
      expect(parseMoneyInput(thousands.text), 1250);
    });

    test('colar texto sem número deixa vazio', () {
      final v = _formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: 'abc', selection: TextSelection.collapsed(offset: 3)),
      );
      expect(v.text, '');
    });

    test('digitar no meio mantém o cursor depois do dígito digitado', () {
      // "1.250" com cursor depois do "1" → digita "9" → "19.250" ...
      final start = _type('1250').copyWith(selection: const TextSelection.collapsed(offset: 1));
      final v = _formatter.formatEditUpdate(
        start,
        const TextEditingValue(text: '19.250', selection: TextSelection.collapsed(offset: 2)),
      );
      expect(v.text, '19.250');
      expect(v.selection.end, 2);
    });
  });

  group('formatMoneyInput / parseMoneyInput', () {
    test('ida e volta', () {
      expect(formatMoneyInput(1234567.8), '1.234.567,80');
      expect(parseMoneyInput('1.234.567,80'), 1234567.8);
      expect(formatMoneyInput(0), '0,00');
    });
  });
}
