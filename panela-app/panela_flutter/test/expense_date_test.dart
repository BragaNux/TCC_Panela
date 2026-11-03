// Data da despesa no fuso do aparelho (02/11): a API manda em UTC e a aba
// Despesas agrupa por dia; em UTC, um gasto das 22h em Brasília caía no dia
// seguinte.
import 'package:flutter_test/flutter_test.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';

void main() {
  test('data da despesa vem no horário local, não em UTC', () {
    final e = GroupExpense.fromJson({
      'id': 'e1',
      'descricao': 'Decoração',
      'amount': 90,
      'date': '2026-11-03T01:40:00Z',
      'payerId': 'u1',
      'pagadorNome': 'Alex Souza',
      'participantesCount': 3,
    });
    expect(e.date.isUtc, isFalse);
    expect(e.date, DateTime.utc(2026, 11, 3, 1, 40).toLocal());
  });
}
