// Cobre o "Pix Copia e Cola" que o botão "Copiar código Pix" do Início (1a)
// gera: o CRC16-CCITT-FALSE (vetor clássico + exemplo canônico do manual do
// BCB), a estrutura EMV campo a campo e a normalização de nome/cidade.

import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/utils/pix_brcode.dart';

void main() {
  group('crc16CcittFalse', () {
    test('vetor clássico "123456789" → 29B1', () {
      expect(crc16CcittFalse('123456789'), '29B1');
    });

    test('exemplo canônico do manual do BCB termina em 1D3D', () {
      // Atenção ao GUI em minúsculas: o mesmo payload com `BR.GOV.BCB.PIX`
      // dá `F01B` — o CRC cobre o texto literal.
      const payload = '00020126580014br.gov.bcb.pix0136123e4567-e12b-12d1-a456-426655440000'
          '5204000053039865802BR5913Fulano de Tal6008BRASILIA62070503***6304';
      expect(crc16CcittFalse(payload), '1D3D');
    });

    test('sempre 4 dígitos hex maiúsculos (padding à esquerda)', () {
      expect(crc16CcittFalse(''), 'FFFF');
      expect(crc16CcittFalse('A'), matches(RegExp(r'^[0-9A-F]{4}$')));
    });
  });

  group('buildPixBrCode', () {
    test('monta os campos EMV na ordem, com tamanhos certos e CRC válido', () {
      final code = buildPixBrCode(
        chave: 'gabriel@email.com',
        nome: 'Gabriel Braga',
        valor: 510,
      );

      expect(code, startsWith('000201'));
      // 26 = MAI: GUI (0014br.gov.bcb.pix) + chave (01 + 17 + chave) = 18 + 21 = 39
      expect(code, contains('26390014br.gov.bcb.pix0117gabriel@email.com'));
      expect(code, contains('52040000'));
      expect(code, contains('5303986'));
      expect(code, contains('5406510.00'));
      expect(code, contains('5802BR'));
      expect(code, contains('5913Gabriel Braga'));
      expect(code, contains('6006BRASIL'));
      expect(code, contains('62070503***'));
      expect(code, matches(RegExp(r'6304[0-9A-F]{4}$')));
      expect(isValidPixBrCode(code), isTrue);
    });

    test('omite o campo 54 sem valor (ou valor zero)', () {
      final semValor = buildPixBrCode(chave: 'x@y.com', nome: 'X');
      final zero = buildPixBrCode(chave: 'x@y.com', nome: 'X', valor: 0);
      expect(semValor, isNot(contains('54')));
      expect(zero, isNot(contains('5404')));
      expect(isValidPixBrCode(semValor), isTrue);
    });

    test('remove acentos e trunca o nome em 25 e a cidade em 15', () {
      final code = buildPixBrCode(
        chave: '+5551999999999',
        nome: 'Marina Alcântara de Oliveira Júnior',
        cidade: 'São José dos Campos',
        valor: 157.5,
      );
      expect(code, contains('5925Marina Alcantara de Olive'));
      expect(code, contains('6015Sao Jose dos Ca'));
      expect(code, contains('5406157.50'));
      expect(isValidPixBrCode(code), isTrue);
    });

    test('nome vazio cai no fallback; chave vazia é erro', () {
      expect(buildPixBrCode(chave: 'x@y.com', nome: '   '), contains('5909RECEBEDOR'));
      expect(() => buildPixBrCode(chave: '  ', nome: 'X'), throwsArgumentError);
    });

    test('isValidPixBrCode rejeita CRC adulterado', () {
      final code = buildPixBrCode(chave: 'x@y.com', nome: 'X', valor: 1);
      final tampered = '${code.substring(0, code.length - 4)}0000';
      expect(isValidPixBrCode(tampered), code.endsWith('0000'));
      expect(isValidPixBrCode('abc'), isFalse);
    });
  });
}
