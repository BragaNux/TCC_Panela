// Categoria pela descrição (despesa ou reserva), sem rede.

import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/utils/spend_categories.dart';

void main() {
  test('acento e maiúscula não importam', () {
    expect(categoryKeyForDescription('Diária da pousada'), 'hospedagem');
    expect(categoryKeyForDescription('DIARIA'), 'hospedagem');
    expect(categoryKeyForDescription('Pedágio'), 'transporte');
    expect(categoryKeyForDescription('pedagio'), 'transporte');
    expect(categoryKeyForDescription('Cachaça'), 'bebida');
  });

  test('nome de reserva comum marca a categoria', () {
    expect(categoryKeyForDescription('Hospedagem'), 'hospedagem');
    expect(categoryKeyForDescription('Combustível'), 'transporte');
    expect(categoryKeyForDescription('Bebidas'), 'bebida');
    expect(categoryKeyForDescription('Descartáveis'), 'mercado');
    expect(categoryKeyForDescription('Passagem aérea'), 'transporte');
    expect(categoryKeyForDescription('Ingressos do festival'), 'ingresso');
  });

  test('palavra curta só casa inteira', () {
    expect(categoryKeyForDescription('Van pro aeroporto'), 'transporte');
    expect(categoryKeyForDescription('Vantagem'), isNull);
  });

  test('nada conhecido devolve null', () {
    expect(categoryKeyForDescription('Presente da Bruna'), isNull);
    expect(categoryKeyForDescription('   '), isNull);
  });
}
