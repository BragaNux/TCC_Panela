import '../../../../core/utils/spend_categories.dart';
import 'package:flutter/widgets.dart';

/// Nomes de dia da semana em maiúsculo, na forma curta que o handoff usa no
/// divisor de data da aba Despesas ("SÁBADO, 22 DE AGOSTO", "QUINTA, 20 DE
/// AGOSTO" — sem o "-feira"). `DateTime.weekday`: 1 = segunda ... 7 = domingo.
const _weekdays = [
  'SEGUNDA',
  'TERÇA',
  'QUARTA',
  'QUINTA',
  'SEXTA',
  'SÁBADO',
  'DOMINGO',
];

const _months = [
  'JANEIRO',
  'FEVEREIRO',
  'MARÇO',
  'ABRIL',
  'MAIO',
  'JUNHO',
  'JULHO',
  'AGOSTO',
  'SETEMBRO',
  'OUTUBRO',
  'NOVEMBRO',
  'DEZEMBRO',
];

/// "SÁBADO, 22 DE AGOSTO" — formatado à mão (sem depender de
/// `initializeDateFormatting('pt_BR')`, que exigiria um `await` antes do
/// primeiro build) pra manter o widget sem estado assíncrono.
String formatExpenseDateHeader(DateTime date) {
  final weekday = _weekdays[date.weekday - 1];
  final month = _months[date.month - 1];
  return '$weekday, ${date.day} DE $month';
}

/// Ícone da categoria da despesa: a salva ([categoria], despesas novas) ou,
/// nas antigas sem categoria, a inferida pela descrição
/// (`categoryKeyForDescription`), dentro da **mesma** lista do planejamento
/// (HE04/HE21: uma taxonomia e um ícone por categoria no app todo). Nada
/// casou → ícone de "Outros" ([kOtherExpenseIcon]); "Decoração" não marca
/// mais Mercado sozinho (pós-piloto 11b).
IconData iconForExpense(String descricao, {String? categoria}) {
  final key = categoria ?? categoryKeyForDescription(descricao);
  return key == null ? kOtherExpenseIcon : planCategoryFor(key).icon;
}

/// Ícone de "Outros" — despesa sem categoria reconhecida.
final IconData kOtherExpenseIcon = planCategoryFor('outros').icon;

/// "sábado, 22 de agosto de 2026" — data por extenso do detalhe da despesa.
String formatExpenseDateLong(DateTime date) {
  final weekday = _weekdays[date.weekday - 1].toLowerCase();
  final month = _months[date.month - 1].toLowerCase();
  return '$weekday, ${date.day} de $month de ${date.year}';
}
